import SwiftUI
import CallKit

struct ContentView: View {
    @State private var isBlockingEnabled: Bool = PhoneFilter.isBlockingEnabled()
    @State private var inputNumber: String = ""
    @State private var blockedList: [Int64] = PhoneFilter.getRawRules()
    @State private var statusMessage: String = ""

    private var extensionIdentifier: String {
        let mainBundleId = Bundle.main.bundleIdentifier ?? "com.jixi.callblocker"
        return "\(mainBundleId).CallBlockerExtension"
    }

    var body: some View {
        VStack(spacing: 14) {
            Text("CallBlocker")
                .font(.title2.bold())

            Toggle("Bật chặn cuộc gọi", isOn: $isBlockingEnabled)
                .font(.headline)
                .onChange(of: isBlockingEnabled) { newValue in
                    PhoneFilter.setBlockingEnabled(newValue)
                    reloadData()
                }

            TextField("Nhập số điện thoại (VD: 0912345678)", text: $inputNumber)
                .keyboardType(.phonePad)
                .textFieldStyle(.roundedBorder)

            HStack(spacing: 10) {
                Button("Tự điền") {
                    if let clip = UIPasteboard.general.string {
                        let digits = clip.filter { $0.isNumber }
                        if !digits.isEmpty {
                            inputNumber = digits
                        } else {
                            statusMessage = "Clipboard không có số điện thoại"
                        }
                    } else {
                        statusMessage = "Clipboard trống"
                    }
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                Button("Thêm") {
                    if PhoneFilter.addRule(inputNumber) {
                        inputNumber = ""
                        reloadData()
                    } else {
                        statusMessage = "Số điện thoại không hợp lệ"
                    }
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            }

            Button("Cấp quyền & Đồng bộ iOS") {
                reloadData()
            }
            .buttonStyle(.bordered)
            .frame(maxWidth: .infinity)

            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack {
                Text("Đang chặn (\(blockedList.count)):")
                    .font(.headline)
                Spacer()
            }

            List {
                ForEach(blockedList, id: \.self) { number in
                    HStack {
                        Text(formatDisplayNumber(number))
                            .font(.body)
                        Spacer()
                        Button(action: {
                            PhoneFilter.removeRule(number)
                            reloadData()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.title3)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .listStyle(.plain)

            Text("Tạo bởi: Thanh Nhã")
                .font(.footnote)
                .foregroundColor(.gray)
        }
        .padding()
        .onAppear {
            reloadData()
        }
    }

    private func formatDisplayNumber(_ number: Int64) -> String {
        let str = String(number)
        if str.hasPrefix("84") {
            return "0" + str.dropFirst(2) + " (+\(str))"
        }
        return "+\(str)"
    }

    private func reloadData() {
        blockedList = PhoneFilter.getRawRules()
        CXCallDirectoryManager.sharedInstance.reloadExtension(
            withIdentifier: extensionIdentifier
        ) { error in
            DispatchQueue.main.async {
                if let error = error {
                    statusMessage = "Vào Cài đặt > Điện thoại > Chặn cuộc gọi & Nhận diện để bật CallBlocker (\(error.localizedDescription))"
                } else {
                    statusMessage = isBlockingEnabled
                        ? "Đã đồng bộ \(blockedList.count) số với iOS"
                        : "Đã tạm tắt chặn cuộc gọi"
                }
            }
        }
    }
}
# Windows Software Installer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)

[English](README.md) | [Tiếng Việt](README.vi.md)

Công cụ tự động hóa gọn nhẹ trên Windows, cài các phần mềm thiết yếu chỉ với một cú nhấp chuột và tự xóa tệp kịch bản sau khi hoàn tất.

## Tính năng

- Tự xin quyền Administrator.
- Hiện bảng chọn phần mềm. Mặc định tick hết, bạn bỏ tick mục không cần.
- Tự cài winget nếu máy chưa có.
- Tắt QuickEdit để việc lỡ click chuột không làm script bị dừng.
- Hiện tiến trình tổng và ghi các mục bị lỗi ra file log.

## Yêu cầu

- Windows 10 (bản 1809 trở lên) hoặc Windows 11
- Kết nối Internet
- Tài khoản có quyền quản trị

## Danh sách phần mềm

| Nhóm | Phần mềm |
| --- | --- |
| Trình duyệt | Google Chrome, Cốc Cốc, Brave, Opera |
| Liên lạc | Zalo, Zoom, Discord, Telegram |
| Hệ thống | HWiNFO, CPU-Z, CCleaner, Avast Free Antivirus, WinRAR, 7-Zip, LocalSend, UniKey |
| Điều khiển từ xa | AnyDesk, TeamViewer |
| Mật khẩu / AI | 1Password, Bitwarden, ChatGPT, Claude, Grammarly |
| Đa phương tiện | VLC, K-Lite Codec Pack, Spotify, OBS Studio, HandBrake, DaVinci Resolve |
| Đồ họa | Krita, Blender, GIMP, Inkscape, FastStone Image Viewer |
| Lưu trữ / Văn phòng | Dropbox, OneDrive, Foxit Reader, LibreOffice, draw.io, MiKTeX |
| Lập trình | Git, GitHub Desktop, Node.js 16.20.2/20/22/24/26 (nvm), FileZilla, Notepad++, Sublime Text 4, Java JDK 21, Eclipse, VS Code, Cursor |

Thông báo trên màn hình là tiếng Việt không dấu.

## Cấu trúc dự án

```text
windows-software-installer/
├── installers/       # Bộ cài offline (.msi, .exe), không bắt buộc
├── install.bat       # Kịch bản chính
├── LICENSE
├── README.md
└── README.vi.md
```

## Hướng dẫn cài đặt

### Cách 0: Tải từ Release (khuyến nghị)

Nhánh `main` có thể đang sửa dở. Để ổn định, hãy tải bản đã phát hành: [Release mới nhất](https://github.com/ericduong107/windows-software-installer/releases/latest)

### Cách 1: Tải thủ công

1. Mở [`install.bat`](https://github.com/ericduong107/windows-software-installer/blob/main/install.bat) và bấm **Download raw file**.
2. Double-click file và đồng ý cấp quyền Admin.
3. Chọn phần mềm rồi bấm **Cai dat**.

### Cách 2: Cài đặt bằng một dòng lệnh

Script tự xóa chính nó nên không cần thêm lệnh xóa.

CMD:

```bat
curl -fsSL https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat -o "%temp%\install.bat" && "%temp%\install.bat"
```

PowerShell hoặc `Win + R`:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install.bat\"; irm https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat -OutFile $f; Start-Process $f"
```

> **Lưu ý:**
>
> - Dùng liên kết **raw**, không dùng liên kết `github.com/.../blob/...`.
> - File `.bat` cần xuống dòng kiểu **CRLF**. Thêm `*.bat -text` vào `.gitattributes`, rồi commit lại file đã lưu dạng CRLF.
> - Chỉ chạy khi bạn tin tưởng repository, vì mã chạy ngay mà không được xem trước.

### Lệnh cài 4 phần mềm

| Google Chrome, HWInfo, Unikey, Winrar

CMD:

```bat
curl -fsSL https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install4Software.bat -o "%temp%\install4Software.bat" && "%temp%\install4Software.bat"
```

PowerShell hoặc `Win + R`:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install4Software.bat\"; irm https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install4Software.bat -OutFile $f; Start-Process $f"
```

## Cài offline

Đặt file `.msi` hoặc `.exe` vào thư mục `installers` cạnh `install.bat`. Chúng chạy sau các phần mềm đã chọn, `.msi` trước.

- File `.exe` chạy với tham số `/S`. Không phải bộ cài nào cũng cài ngầm được theo cách này.
- Lỗi khi cài offline không được ghi vào log.
- Không áp dụng cho Cách 2, vì cách này chỉ tải riêng script.

## Node.js

Các bản Node.js được cài sau cùng qua nvm-windows. Bản mặc định là bản cài thành công đầu tiên theo thứ tự: 24, 22, 20, 26, 16.20.2. Đổi bản bằng `nvm use <số bản>`.

## Tùy chỉnh danh sách

Mỗi phần mềm là một dòng trong `install.bat`:

```text
::D|<winget ID>|<Tên hiển thị>|<Nhóm>
```

Tìm ID bằng `winget search <tên>`.

## Tự xóa và log lỗi

- Không có lỗi: script tự xóa sau khi bạn bấm một phím.
- Có lỗi: lỗi được lưu vào `cai_loi.txt` ngoài Desktop và script hỏi bạn có muốn xóa không.
- File bị xóa không vào Thùng rác. Hãy giữ bản sao nếu còn dùng.

## Xử lý sự cố

- **Không cài được winget:** cài "App Installer" từ Microsoft Store, khởi động lại rồi chạy lại.
- **Một phần mềm bị lỗi:** kiểm tra mạng, rồi thử `winget install --id <ID> -e`.
- **Không tìm thấy nvm:** khởi động lại rồi chạy `nvm install <số bản>`.

## Giấy phép

Dự án này được phát hành theo Giấy phép MIT — xem tệp [LICENSE](LICENSE) để biết thêm chi tiết.

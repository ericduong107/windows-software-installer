# Windows Software Installer

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE) 
![Platform](https://img.shields.io/badge/Platform-Windows-0078D6?logo=windows)

[English](README.md) | [Tiếng Việt](README.vi.md)

Một công cụ tự động hóa gọn nhẹ trên Windows giúp cài đặt các gói phần mềm thiết yếu chỉ với một cú nhấp chuột và tự động dọn dẹp (xóa) tệp kịch bản sau khi hoàn tất.

## Cấu trúc dự án

```text
windows-software-installer/
├── softwares/        # Thư mục chứa các tệp cài đặt phần mềm (.exe, .msi, v.v.)
├── install.bat       # Kịch bản batch chính để chạy cài đặt và tự xóa
├── LICENSE           # Giấy phép MIT
└── README.md         # Tài liệu hướng dẫn
```

## Hướng dẫn cài đặt

### Cách 0: Khuyến nghị - Cài đặt từ Release (ổn định hơn)

Chạy trực tiếp từ nhánh đang phát triển (`main`) có thể gặp lỗi nếu script đang được chỉnh sửa hoặc fix bug dở dang. Để ổn định, bạn nên tải `install.bat` từ **GitHub Releases** của phiên bản đã phát hành (ví dụ `v1.0.1` hoặc `latest`):

### Cách 1: Tải về thủ công

| Tải file này về máy [`install.bat`](https://github.com/ericduong107/windows-software-installer/blob/main/install.bat)
> Rồi double-click, khi hiển thị thông báo cấp quyền Admin thì bấm cấp quyền và chọn các ứng dụng muốn cài thôi.

### Cách 2: Cài đặt bằng một dòng lệnh

Windows không hỗ trợ chạy trực tiếp tệp `.bat` từ một URL, nhưng bạn có thể sử dụng **một dòng lệnh** để tải tệp vào thư mục tạm (`TEMP`), thực thi và tự động xóa sau đó.

#### Sử dụng CMD

Mở Command Prompt (chọn Run as administrator nếu cần) và chạy lệnh:

```bat
curl -fsSL https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat -o "%temp%\install.bat" && "%temp%\install.bat" && del "%temp%\install.bat"
```

#### Sử dụng PowerShell (hoặc hộp thoại Win+R)

Mở PowerShell (chọn Run as administrator nếu cần) hoặc nhấn tổ hợp phím `Win + R` rồi dán lệnh sau:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install.bat\"; irm https://raw.githubusercontent.com/ericduong107/windows-software-installer/main/install.bat -OutFile $f; Start-Process $f -Wait; Remove-Item $f -Force"
```

> **Lưu ý quan trọng:**
>
> * Phải sử dụng liên kết **raw** (`raw.githubusercontent.com`), không dùng liên kết `github.com/.../blob/...`.
> * Tệp `.bat` trên GitHub nên có kiểu xuống dòng **CRLF**. Nếu dùng LF thì file `.bat` có thể gặp lỗi khó hiểu (nhất là với lệnh `goto` và label). Bạn có thể thêm file `.gitattributes` với nội dung `*.bat -text`, sau đó commit lại file `.bat` ở dạng CRLF.
> * Nếu script cần quyền quản trị, hãy mở CMD hoặc PowerShell bằng **Run as administrator** trước khi dán lệnh.
> * Chỉ nên chạy lệnh kiểu này khi bạn thực sự tin tưởng repository, vì mã nguồn sẽ thực thi ngay lập tức mà không được xem trước.

## Giấy phép

Dự án này được phát hành theo Giấy phép MIT — xem tệp [LICENSE](LICENSE) để biết thêm chi tiết.

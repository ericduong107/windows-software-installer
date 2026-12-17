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

### Cách 1: Tải về thủ công

1. Tải xuống kho lưu trữ (repository) này dưới dạng tệp `.zip` hoặc clone bằng Git:

   ```cmd
   git clone https://github.com/USER/REPO.git
   ```
2. Giải nén thư mục (nếu bạn tải tệp `.zip`).
3. Đặt các tệp cài đặt phần mềm (`.exe`, `.msi`, v.v.) vào trong thư mục `softwares/` nếu chưa có sẵn.
4. Nhấp chuột phải vào tệp `install.bat` và chọn **Run as administrator** (Chạy với quyền quản trị viên).
5. Chờ quá trình cài đặt hoàn tất. Tệp kịch bản sẽ tự động xóa chính nó sau khi xong.

### Cách 2: Cài đặt bằng một dòng lệnh

Windows không hỗ trợ chạy trực tiếp tệp `.bat` từ một URL, nhưng bạn có thể sử dụng **một dòng lệnh** để tải tệp vào thư mục tạm (`TEMP`), thực thi và tự động xóa sau đó.

#### Sử dụng CMD

Mở Command Prompt (chọn Run as administrator nếu cần) và chạy lệnh:

```bat
curl -fsSL https://raw.githubusercontent.com/USER/REPO/main/install.bat -o "%temp%\install.bat" && "%temp%\install.bat" && del "%temp%\install.bat"
```

#### Sử dụng PowerShell (hoặc hộp thoại Win+R)

Mở PowerShell (chọn Run as administrator nếu cần) hoặc nhấn tổ hợp phím `Win + R` rồi dán lệnh sau:

```powershell
powershell -NoProfile -Command "$f=\"$env:TEMP\install.bat\"; irm https://raw.githubusercontent.com/USER/REPO/main/install.bat -OutFile $f; Start-Process $f -Wait; Remove-Item $f -Force"
```

> **Lưu ý quan trọng:**
>
> * Thay `USER`, `REPO`, `main` cho đúng với tên người dùng, tên repo và nhánh (branch) của bạn. Phải sử dụng liên kết **raw** (`raw.githubusercontent.com`), không dùng liên kết `github.com/.../blob/...`.
> * Tệp `.bat` trên GitHub nên có kiểu xuống dòng **CRLF**. Nếu dùng LF thì file `.bat` có thể gặp lỗi khó hiểu (nhất là với lệnh `goto` và label). Bạn có thể thêm file `.gitattributes` với nội dung `*.bat -text`, sau đó commit lại file `.bat` ở dạng CRLF.
> * Nếu script cần quyền quản trị, hãy mở CMD hoặc PowerShell bằng **Run as administrator** trước khi dán lệnh.
> * Chỉ nên chạy lệnh kiểu này khi bạn thực sự tin tưởng repository, vì mã nguồn sẽ thực thi ngay lập tức mà không được xem trước.

## Giấy phép

Dự án này được phát hành theo Giấy phép MIT — xem tệp [LICENSE](LICENSE) để biết thêm chi tiết.

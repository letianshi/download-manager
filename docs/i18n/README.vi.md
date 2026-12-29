<div align="center">

<img src="../images/icon.png" width="112" alt="">

# Mac Download Manager

Trình quản lý tải xuống cho macOS với nhiều kết nối cho mỗi tệp.

[![Release](https://img.shields.io/github/v/release/letianshi/mac-download-manager?label=release&color=1f6feb)](https://github.com/letianshi/mac-download-manager/releases/latest) ![macOS 14+](https://img.shields.io/badge/macOS-14%2B-1f2937) ![Apple silicon](https://img.shields.io/badge/Apple%20silicon-arm64-1f2937) [![License](https://img.shields.io/badge/license-PolyForm%20Noncommercial-8a6d3b)](../../LICENSE)

[Cài đặt Mac Download Manager](#install) · [Tính năng](#features) · [Giới hạn](#limits) · [Tài liệu](#documentation)

<sub>[English](../../README.md) · [简体中文](../../README.zh-CN.md) · [繁體中文](README.zh-Hant.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Italiano](README.it.md) · [Português](README.pt.md) · [Nederlands](README.nl.md) · [Svenska](README.sv.md) · [Polski](README.pl.md) · [Čeština](README.cs.md) · [Magyar](README.hu.md) · [Română](README.ro.md) · [Ελληνικά](README.el.md) · [Русский](README.ru.md) · [Українська](README.uk.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [עברית](README.he.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [বাংলা](README.bn.md) · [தமிழ்](README.ta.md) · [ไทย](README.th.md) · **Tiếng Việt** · [Bahasa Indonesia](README.id.md) · [Bahasa Melayu](README.ms.md) · [Filipino](README.fil.md) · [日本語](README.ja.md) · [한국어](README.ko.md)</sub>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="images/main-vi-dark.webp">
  <img src="images/main-vi.webp" width="900" alt="Mac Download Manager">
</picture>

</div>

- **Nhanh.** Chia tệp lớn thành nhiều đoạn, tối đa 32 kết nối cho mỗi tệp.
- **Không sợ gián đoạn.** Tự tiếp tục sau khi mất mạng hoặc máy ngủ. Nếu liên kết hết hạn, hãy nhập liên kết mới rồi tải tiếp. Trước khi ghép, ứng dụng kiểm tra rằng tệp không thay đổi.
- **Làm việc cùng trình duyệt.** Nhận các lượt tải từ Chrome và cho chọn chất lượng video ngay trên trang.
- **Riêng tư.** Không tài khoản, không quảng cáo, không phân tích sử dụng. Tiện ích không đọc cookie.

<a id="install"></a>

## Cài đặt Mac Download Manager

Cần máy Mac dùng chip Apple (M1 trở lên) và macOS 14 trở lên.

### Terminal

```bash
curl -fsSL https://github.com/letianshi/mac-download-manager/raw/main/install.sh | bash
```

Tập lệnh tải phiên bản mới nhất, kiểm tra SHA-256 rồi cài đặt. Để cập nhật, hãy thoát ứng dụng và chạy lại dòng này. Cách này thường bỏ qua bước kiểm tra của macOS với ứng dụng tải về, nên bạn có thể đọc [install.sh](../../install.sh) trước.

### Ảnh đĩa

1. [Ảnh đĩa (.dmg)](https://github.com/letianshi/mac-download-manager/releases/latest)
2. Kéo Mac Download Manager vào thư mục “**Ứng dụng**”.
3. Mở Mac Download Manager từ “**Ứng dụng**”. macOS sẽ báo không thể xác minh nhà phát triển. Bấm “**Xong**”.
4. Mở “**Cài đặt hệ thống**” → “**Quyền riêng tư & Bảo mật**”, cuộn xuống Mac Download Manager rồi bấm “**Vẫn mở**”. Chỉ cần làm một lần.
5. Chọn ngôn ngữ, sau đó đọc và chấp nhận điều khoản.

### Kết nối trình duyệt

Làm theo các bước trong Mac Download Manager để kết nối Chrome:

1. Mở Chrome, dán chrome://extensions vào thanh địa chỉ và nhấn Return.
2. Bật “Chế độ dành cho nhà phát triển” ở góc trên bên phải trang và để nguyên như vậy.
3. Kéo thư mục Mac Download Manager Extension từ Finder vào trang đó.

<a id="features"></a>

## Tính năng

- **Tải xuống:** nhiều địa chỉ cho một tệp, hàng đợi và lịch, liên kết hàng loạt và đánh số, Metalink, BitTorrent và liên kết magnet, kiểm tra MD5 và SHA.
- **Nguồn:** GitHub, Hugging Face, Internet Archive, Dropbox, Google Drive, pixeldrain, WebDAV, SFTP, công cụ lấy trang web và plug-in.
- **Video và âm thanh:** ghi phát trực tiếp HLS, cắt đoạn, phụ đề, danh sách phát, M4A và MP3, nén HEVC, GIF và tạo phụ đề từ lời nói ngay trên Mac (macOS 26 trở lên).
- **Sắp xếp và tự động:** danh mục, đặt tên tự động, quy tắc cho trang web, giải nén, tìm tệp trùng, đăng ký theo dõi, giới hạn tốc độ theo giờ, phím tắt và sao lưu cài đặt.
- **Điều khiển:** điện thoại, dòng lệnh, trợ lý AI (MCP) và tập lệnh aria2. Ban đầu tất cả đều tắt.

<a id="limits"></a>

## Giới hạn

- Không hỗ trợ nội dung có DRM như Netflix và Spotify. Ứng dụng không vượt qua thanh toán, đăng nhập hay xác minh con người.
- Trang web thay đổi thường xuyên nên không phải trang nào cũng dùng được. Đến nay ứng dụng mới được thử trên một máy Mac, và bản dịch chưa được người bản ngữ kiểm tra.

<a id="documentation"></a>

## Tài liệu

Hướng dẫn chi tiết có bằng tiếng Anh và tiếng Trung:

- [Common questions](../faq.md)
- [Command line, AI assistants and phone](../automation.md)
- [Plug-ins](../plugins.md)
- [Development](../development.md)

<a id="license"></a>

## Giấy phép

Copyright © 2026 lts. [PolyForm Noncommercial 1.0.0](../../LICENSE)

Chỉ miễn phí cho mục đích phi thương mại. Không được bán, thu phí truy cập hoặc đưa vào sản phẩm trả tiền. Khi chia sẻ, hãy giữ Required Notice trong LICENSE.

Chỉ tải nội dung thuộc về bạn hoặc bạn được phép tải. Phần mềm được cung cấp nguyên trạng, không bảo hành. Dự án không liên kết với Apple Inc. Mac và macOS là nhãn hiệu của Apple Inc.

[Điều khoản sử dụng](../../TERMS.md) · [Chính sách quyền riêng tư](../../PRIVACY.md) · [THIRD_PARTY.md](../../THIRD_PARTY.md)

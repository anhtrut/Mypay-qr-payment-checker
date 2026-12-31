# Cài đặt

## Cài bằng một lệnh (nên dùng)

Windows (PowerShell):

```powershell
irm https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/install.ps1 | iex
```

Không muốn gõ lệnh trên Windows? Tải [Mypay-Setup.cmd](https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/Mypay-Setup.cmd) rồi bấm đúp; file này chạy đúng lệnh trên. Windows có thể cảnh báo file tải từ internet: chọn **More info** → **Run anyway**, hoặc **Run**.

macOS, Linux:

```bash
curl -fsSL https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/install.sh | sh
```

Lệnh sẽ hỏi bạn muốn dùng bản nào:

|                              | Ứng dụng                                       | Docker |
| ---------------------------- | ---------------------------------------------- | ------ |
| Cần có sẵn                   | Không cần gì                                   | [Docker Desktop](https://www.docker.com/products/docker-desktop/) (Windows, macOS) hoặc Docker Engine với Compose 2.24 trở lên (Linux), đang chạy |
| MB Bank, ACB và Techcombank  | Dùng Chrome, Chromium hoặc Edge trên máy bạn   | Dùng trình duyệt có sẵn trong image |
| Bộ nhớ khi rảnh              | Khoảng 20 MB                                   | Khoảng 10 MB, chưa tính Docker |

Cả hai đều luôn bật: Mypay tự chạy khi mở máy và tự bật lại nếu bị dừng. Trên Windows và macOS, "mở máy" nghĩa là khi bạn đăng nhập. Máy đang ngủ thì không thấy được tiền về. Trên Windows và macOS, bản ứng dụng giữ cho máy không tự ngủ (màn hình vẫn tắt; đặt `KEEP_AWAKE=false` để bỏ). Gập máy tính xách tay thì máy vẫn ngủ, còn với Docker hoặc Linux có màn hình, bạn phải tự tắt chế độ ngủ.

Lệnh cài đặt Mypay vào thư mục `mypay` trong thư mục cá nhân của bạn, khởi động, rồi in ra địa chỉ và mật khẩu dashboard. Muốn cập nhật thì chạy lại đúng lệnh đó; với kiểu ứng dụng, nếu bản mới không khởi động được thì bản trước đó tự chạy lại. Muốn cài ở chỗ khác, đặt biến `MYPAY_DIR` trước. Muốn bỏ qua câu hỏi, đặt `MYPAY_MODE` là `app` hoặc `docker`. Trên Linux, nếu bạn đang dùng tài khoản root thì hãy chọn Docker hoặc đăng nhập bằng tài khoản thường: khi đó Chrome không có sandbox, nên lệnh này không cài kiểu ứng dụng bằng root, trừ khi bạn đặt `MYPAY_MODE=app`. Bạn có thể đọc nội dung trước khi chạy: [install.ps1](../../scripts/install.ps1), [install.sh](../../scripts/install.sh).

Trên Windows Server 2012 R2 và các phiên bản Windows cũ hơn, trình cài tự chọn asset riêng `mypay-win2012r2-x64.exe`. Bản này dùng target Rust [`x86_64-win7-windows-msvc`](https://doc.rust-lang.org/rustc/platform-support/win7-windows-msvc.html), thuộc Tier 3 nên không có cùng mức bảo đảm của dự án Rust như các target cấp cao hơn. Trang target ghi maintainer kiểm thử hằng đêm trên hạ tầng riêng. CI của fork kiểm tra bước biên dịch ứng dụng, còn hoạt động thực tế trên Server 2012 R2 chưa được xác minh. Windows Server 2012 R2 đã hết hỗ trợ bảo mật, và Chrome 109 là bản Chrome cuối cùng hỗ trợ hệ điều hành này. Nên dùng hệ điều hành máy chủ còn hỗ trợ khi truy cập tài khoản tài chính thật. Ứng dụng Windows khởi động khi tài khoản đăng nhập và được quản lý bởi Task Scheduler, vì vậy sau khi VPS khởi động lại, tài khoản đó cần đăng nhập thì Mypay mới chạy.

Lệnh này còn tạo biểu tượng **Mypay** để mở dashboard trong cửa sổ riêng, qua Chrome hoặc Edge, hoặc bằng trình duyệt mặc định nếu máy không có cả hai. Biểu tượng nằm trên màn hình chính và trong Start menu (Windows), trong thư mục Applications ở thư mục cá nhân (macOS), hoặc trong danh sách ứng dụng (Linux có màn hình). Mypay chạy ngầm, nên bạn đóng cửa sổ đó lúc nào cũng được.

Mypay dùng cổng 3001. Nếu chương trình khác đang dùng cổng này ở lần cài đầu, lệnh sẽ lấy cổng trống kế tiếp và ghi vào `.env`. Muốn đổi cổng sau này, sửa `PORT` trong file đó rồi chạy lại lệnh cài đặt, biểu tượng cũng được cập nhật theo. Nhớ đổi cả địa chỉ trong web của bạn.

![Trang đăng nhập của Mypay](../images/login.vi.png)

## Cài từ mã nguồn

### Bằng Docker

1. Tải mã nguồn (**Code → Download ZIP** trên GitHub, hoặc `git clone`) rồi mở cửa sổ lệnh trong thư mục đó.
2. Chạy:

   ```bash
   docker compose up -d --build
   ```

   Lần build đầu có thể mất vài phút.

3. Đọc mật khẩu dashboard ở dòng `ADMIN_PASSWORD`:

   ```bash
   docker compose exec app cat config/mypay.env
   ```

4. Mở <http://localhost:3001> và đăng nhập.

### Tự build

Để chạy Mypay không cần Docker, bạn cần:

- Rust stable
- CMake, trình biên dịch C/C++ và `clang` (`libclang`)
- Trên Windows, thêm [NASM](https://www.nasm.us/)
- Chrome, Chromium hoặc Edge, nếu dùng MB Bank, ACB hoặc Techcombank

```bash
cp .env.example .env
cargo run --release
```

Mở <http://localhost:3001> và đăng nhập. Mật khẩu dashboard nằm trong `config/mypay.env`. Toàn bộ cài đặt có trong [config.example.yml](../../config/config.example.yml).

Muốn Mypay chạy mà không cần mở cửa sổ lệnh, hãy dừng nó rồi chạy `cargo run --release -- install`.

## Dữ liệu và các lệnh thường dùng

Dữ liệu nằm trong thư mục `mypay`: `config/` (`config.yml`, `mypay.env`, `mypay.db`) và `.browser-data/`. Hãy giữ kín cả hai, vì chúng chứa mật khẩu, lịch sử giao dịch và phiên đăng nhập ngân hàng. Chạy các lệnh dưới đây trong thư mục đó.

Nếu máy này còn có tài khoản của người khác, hãy dùng bản Docker cho MB Bank, ACB và Techcombank. Khi không dùng Docker, chương trình của họ có thể truy cập vào Chrome mà Mypay đang điều khiển trong lúc nó mở.

### Mật khẩu được mã hóa

Mypay mã hóa thông tin đăng nhập ngân hàng, token và mật khẩu proxy trong `config.yml` khi khởi động và mỗi lần bạn lưu trên dashboard. Người chỉ có được một bản sao của file đó thì không đọc được. Khóa nằm ở chỗ khác:

| Nơi chạy Mypay       | Khóa |
| -------------------- | ---- |
| Ứng dụng trên Windows | `config/config.key`, chỉ tài khoản Windows của bạn trên máy này mở được |
| Ứng dụng trên macOS  | Trong keychain của bạn, tên là Mypay |
| Ứng dụng trên Linux  | `~/.config/mypay/config.key` |
| Docker               | `.browser-data/config.key` |

- **Docker:** bản sao lưu có cả `config/` lẫn `.browser-data/` thì cũng có luôn khóa. Hãy cất riêng hai thư mục, hoặc đặt `MYPAY_KEY_FILE` tới một file trong thư mục khác mà bạn gắn vào container. Thư mục đó phải còn nguyên khi container được thay.
- **Mất khóa:** Mypay không khởi động và báo giá trị nào không đọc được. Hãy trả khóa về chỗ cũ, hoặc ghi lại mật khẩu và token trong `config.yml`.
- **Chuyển sang máy khác, quay về bản cũ, hoặc đổi giữa ứng dụng và Docker:** trước tiên hãy đưa mật khẩu về dạng chữ thường. Tắt ứng dụng bằng `./mypay uninstall`, rồi chạy `./mypay decrypt-config`. Với Docker, chạy `docker compose down`, rồi `docker compose run --rm app mypay decrypt-config`. Lần khởi động sau sẽ mã hóa lại. Bản 0.2.3 trở về trước không khởi động được với file đã mã hóa.

### Bản ứng dụng

| Việc cần làm                               | Lệnh                  |
| ------------------------------------------ | --------------------- |
| Áp dụng thay đổi trong `config/` hoặc `.env` | `./mypay install`   |
| Tắt, và không tự chạy nữa                  | `./mypay uninstall`   |
| Bật lại                                    | `./mypay install`     |

Nhật ký nằm trong `mypay.log`. Lệnh `uninstall` giữ lại dữ liệu; muốn xóa hết thì xóa cả thư mục và biểu tượng Mypay. Mypay tự đăng ký với systemd (Linux), launchd (macOS) hoặc Task Scheduler (Windows), không cần quyền quản trị. Trên Linux, trong thư mục của tài khoản mình thì chạy lệnh này không kèm `sudo`. Nếu Mypay báo sẽ dừng khi bạn đăng xuất, hãy chạy lệnh `sudo loginctl enable-linger` mà nó hiện ra. Lệnh `install` không hỗ trợ Linux không có systemd. Mypay chỉ đọc cài đặt từ `.env` và `config/`, không đọc biến trong cửa sổ lệnh của bạn.

### Bản Docker

| Việc cần làm                                  | Lệnh                                          |
| --------------------------------------------- | --------------------------------------------- |
| Xem nhật ký                                   | `docker compose logs -f app`                  |
| Áp dụng thay đổi trong `config/`              | `docker compose restart app`                  |
| Áp dụng thay đổi trong `.env`                 | `docker compose up -d`                        |
| Tắt, và không tự chạy nữa                     | `docker compose down`                         |

Sau khi sửa mã nguồn, chạy `docker compose up -d --build` để dùng bản mới.

Trong container, Mypay chạy bằng người dùng thường, không phải root: chủ của thư mục `config`, hoặc người dùng 10001 nếu chủ là root. Trên Linux, các file trong `config/` khi đó thuộc về người dùng này, nên có thể bạn cần `sudo` để sửa.

Trên Windows và macOS, lệnh cài đặt còn cho Docker Desktop tự chạy khi bạn đăng nhập. Muốn bỏ, tắt **Docker Desktop for Mypay** trong Task Manager > Startup apps, hoặc trên macOS xóa `~/Library/LaunchAgents/io.github.namhuynh208.mypay.docker.plist`.

## Thử trước khi kết nối ngân hàng

Trên dashboard, bấm **Thử ngay** trong khung **Bắt đầu**, hoặc bật **Giả lập** trong **Cài đặt**. Sau đó tạo một giao dịch giả ở trang **Giao dịch**.

Nhớ tắt giả lập trước khi bán hàng thật.

## Cho máy khác truy cập Mypay

Đa số web không cần phần này. Mypay tự gọi tới web khi có tiền về, nên web đặt ở đâu cũng [chỉ cần webhook](api.md#khi-web-không-gọi-được-vào-mypay). Bạn chỉ cần phần này để gọi API từ máy khác, hoặc mở dashboard khi không ở nhà.

Mypay chỉ nghe trên chính máy đang chạy nó (đổi bằng `MYPAY_HOST`). Nếu web của bạn đặt ở nơi khác, hãy đưa Mypay ra ngoài qua HTTPS bằng Cloudflare Tunnel hoặc reverse proxy như Caddy, Nginx. Đừng mở cổng 3001 ra internet: mật khẩu và token sẽ đi qua HTTP không mã hóa. Proxy phải giữ header `Host` hoặc gửi `X-Forwarded-Host`; Cloudflare Tunnel và Caddy tự làm việc này, Nginx cần `proxy_set_header Host $host;`.

Muốn bảo vệ chặt hơn, dùng [Cloudflare Access thay cho mật khẩu](dashboard.md#cloudflare-access-thay-cho-mật-khẩu).

📦 SNBDG-tool — Trình tải & cài đặt APK tự động cho Termux
SNBDG-tool là một script Bash chạy trên Termux (Android) , cho phép tự động tải các file APK từ link MediaFire và cài đặt chúng vào môi trường máy ảo (hoặc thiết bị đã root) với giao diện terminal trực quan. Script được phát triển theo hướng “vibe code” với sự hỗ trợ của Claude và vẫn đang trong quá trình hoàn thiện.

🧠 Ngôn ngữ & nền tảng
Thành phần	Chi tiết
Ngôn ngữ	Bash (Shell script thuần)
Môi trường chạy	Termux trên Android
Yêu cầu quyền	Root (hoặc cấp quyền root cho Termux trên máy ảo)
Công cụ phụ thuộc	curl, aria2, grep (script tự cài nếu thiếu)
Giao diện	Terminal UI với màu ANSI, thanh tiến độ, logo động, tự động co giãn theo kích thước màn hình
⚙️ Chức năng chính
Script thực hiện một luồng công việc khép kín gồm các bước:

Khởi tạo môi trường — Tạo thư mục làm việc ~/apk, kiểm tra root (chỉ cảnh báo, không dừng hẳn nếu không có root).

Tải APK từ MediaFire — Sử dụng aria2c để tải file với khả năng thử lại nhiều lần, xoay vòng User-Agent nếu cần.

Theo dõi tiến độ — Hiển thị thanh tiến độ mượt (chia nhỏ đến 1/8 ô) cho từng file đang tải.

Cài đặt APK — Dùng pm install (thông qua su) để cài các gói đã tải lên hệ thống.

Rollback — Lưu danh sách package trước khi cài (pm list packages -3) để có thể khôi phục nếu cần.

Xử lý tín hiệu — Bắt INT/TERM để dọn dẹp tiến trình con (aria2c, termux-wake-unlock) và khôi phục trạng thái terminal khi người dùng hủy giữa chừng.

Lưu ý: Script không tự động vượt qua giới hạn root. Nếu thiết bị không có root, quá trình cài đặt có thể thất bại ở bước cuối. Chế độ --demo cho phép xem trước giao diện mà không cần root hoặc mạng.

🚀 Cách sử dụng
1. Cài đặt Termux
Tải Termux từ F-Droid (khuyến nghị) hoặc GitHub chính thức. Không dùng bản từ Google Play vì đã lỗi thời.

2. Cấp quyền root (nếu dùng máy ảo hoặc thiết bị đã root)
bash
su -c id
# Nếu trả về uid=0 là đã có root
Nếu Termux chưa được cấp quyền root, hãy mở ứng dụng quản lý root (Magisk, SuperSU…) và cấp quyền cho Termux.

3. Chạy script
Có hai cách để dùng script:

Cách A — Chạy trực tiếp từ link raw (khuyên dùng cho lần đầu)
bash
bash <(curl -fsSL https://raw.githubusercontent.com/suynghibangdaugoi/SNBDG-tool/main/Runv1.62)
Lệnh trên sẽ tải script Runv1.62 và thực thi ngay trong Termux.

Cách B — Tải về máy rồi chạy
bash
curl -fsSL -o snbdg_run.sh https://raw.githubusercontent.com/suynghibangdaugoi/SNBDG-tool/main/Runv1.62
bash snbdg_run.sh
4. Chế độ xem trước giao diện (--demo)
Nếu chỉ muốn xem giao diện mà không cần root và không cần mạng:

bash
bash ~/apk/run.sh --demo
Chế độ này bỏ qua bước tải và cài đặt, chỉ mô phỏng luồng hiển thị.

🖥️ Giao diện & trải nghiệm
Logo động — Tự động chọn kích thước logo (big / small / none) tùy theo số dòng và cột của terminal.

Thanh tiến độ 1/8 ô — Hiển thị mượt mà tiến độ tải từng file, có màu sắc riêng cho từng trạng thái.

Tự động thích ứng — Khi bật bàn phím ảo (màn hình thu nhỏ), giao diện tự thu gọn để không bị tràn.

Xử lý lỗi & log — Mọi lỗi được ghi vào ~/apk/run.log và ~/apk/err.log để tiện tra cứu sau.

📁 Cấu trúc thư mục làm việc
Sau khi chạy, script tạo và sử dụng các file/thư mục sau trong ~/apk/:

Đường dẫn	Mục đích
~/apk/run.sh	Bản sao script chính (được tạo tự động)
~/apk/.t/	Thư mục tạm chứa file trạng thái
~/apk/run.log	Log sự kiện (lỗi, trạng thái từng file)
~/apk/err.log	Log lỗi stderr
~/apk/.before	Danh sách package trước khi cài (phục vụ rollback)
~/apk/*.apk	Các file APK đã tải về
⚠️ Lưu ý quan trọng
Root là bắt buộc để cài đặt thực sự. Nếu không có root, script vẫn tải file nhưng bước pm install sẽ thất bại.

Chỉ dùng cho mục đích cá nhân / học tập. Việc cài APK từ nguồn không chính thức (MediaFire) luôn tiềm ẩn rủi ro bảo mật. Hãy chắc chắn bạn tin tưởng nguồn file trước khi cài.

Script đang trong quá trình phát triển — một số tính năng có thể thay đổi hoặc chưa ổn định.

Không chạy script với quyền root nếu bạn không hiểu rõ nội dung. Bạn có thể đọc toàn bộ mã nguồn trước khi thực thi.

🧪 Gỡ lỗi & ghi log
Bật chế độ debug bằng biến môi trường:

bash
DBG=1 bash snbdg_run.sh
Khi đó, mọi lệnh sẽ được ghi vào ~/apk/debug.log và set -x được bật.

Nếu script bị treo hoặc thoát bất thường, kiểm tra:

bash
tail -n 50 ~/apk/run.log
tail -n 50 ~/apk/err.log
📄 Giấy phép & ghi công
Repository: suynghibangdaugoi/SNBDG-tool

Tác giả: suynghibangdaugoi

Phát triển với sự hỗ trợ của Claude (vibe code)

Giấy phép: Chưa được khai báo trong repository. Vui lòng liên hệ tác giả trước khi sử dụng cho mục đích thương mại hoặc phân phối lại.

🔗 Liên kết hữu ích
Chạy trực tiếp (raw):
https://raw.githubusercontent.com/suynghibangdaugoi/SNBDG-tool/main/Runv1.62

Trang GitHub:
https://github.com/suynghibangdaugoi/SNBDG-tool

Tóm lại: Đây là một script Bash gọn nhẹ, giao diện đẹp, tự động hóa việc tải APK từ MediaFire và cài đặt lên Termux. Phù hợp cho người dùng đã có root và muốn thử nghiệm nhanh các gói APK trong môi trường máy ảo. Hãy dùng có trách nhiệm và luôn kiểm tra nguồn file trước khi cài đặt.

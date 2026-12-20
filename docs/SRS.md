# BREAKCOVER — SRS v0.1 (bản tra cứu)

> Nguồn chuẩn: `BREAKCOVER_SRS_v0.1.docx`, phiên bản 0.1 ngày 18/12/2026. Tài liệu này diễn giải lại để tra cứu trong repository, không thay thế bản gốc.

## Phạm vi

P0 gồm PC chuột/bàn phím, 1v1, một bản đồ nhà kho, AR và Pistol. Ngoài P0: xếp hạng, cửa hàng, lưu tiến trình, mobile và matchmaking liên server. P1/P2 không được triển khai khi chưa được đưa vào kế hoạch riêng.

## Vòng đời trận

- MAT-01: đủ hai người thì chia đầu sân, đếm ngược 3 giây, khóa di chuyển và bắn.
- MAT-02: mỗi hiệp reset 500 HP, 2 lượt trượt, đạn, vật chắn, vật phẩm và capture; đổi đầu sân.
- MAT-03: 0 HP thua; double KO trong cùng bước mô phỏng là hòa.
- MAT-04/05: giây 60 mở vùng bán kính 8 stud; giữ một mình 8 giây liên tục để thắng; rời vùng hoặc tranh chấp thì reset.
- MAT-06: giây 90 so HP, bằng HP thì hòa.
- MAT-07: khóa damage sau kết quả, hiện kết quả 5 giây; thắng 3 hiệp hoặc phân định sau hiệp 5.
- MAT-08: rời giữa trận bị xử thua; rời trước hiệp đầu quay về chờ.
- Thứ tự kết thúc đồng thời: damage → capture → so HP.

## Núp và vật chắn

- COV-01: tự núp tại điểm hợp lệ gần nhất trong 2 stud.
- COV-02: giữ aim để ló trong 0,25 giây; chỉ bắn khi nòng đã vượt mép và aim hoàn tất.
- COV-03: raycast quyết định phần cơ thể hoặc chắn đầu tiên bị trúng; núp không tạo miễn nhiễm.
- COV-04: Space/đi ra xa để rời; phải ra ngoài 2 stud trước khi tự bắt lại cùng điểm.
- COV-05: 0 durability thì bỏ collision và cover point; viên phá chắn không xuyên người.
- COV-06: phản hồi ở 75%, 50%, 25%; collision giữ nguyên đến khi vỡ.

| Loại | Durability |
|---|---:|
| WoodCrate | 200 |
| WoodFence | 300 |
| MetalCrate | 400 |
| Sandbag | 600 |
| BrickWall | 800 |
| Concrete | 1200 |

## Trượt

- SLD-01: Ctrl + WASD theo tám hướng; chuẩn hóa vector chéo.
- SLD-02: chỉ khi sống, hiệp active, còn lượt, không reload và cách lần bắt đầu trước ít nhất 1 giây.
- SLD-03: tối đa 15 stud/0,65 giây; khóa hướng, bắn và reload; dừng trước vật cản.
- SLD-04: hitbox thấp hơn, giảm 30% damage nhận; kết thúc có thể tự núp.
- SLD-05: tối đa 2 lượt, hồi tuần tự mỗi 6 giây; dùng lượt hai không reset mốc đang chạy.
- SLD-06 là P1, chưa triển khai.

## Damage và vũ khí P0

Server raycast từ nòng súng, chỉ mục tiêu đầu tiên nhận tác động. Tay/chân tính như thân. Damage khi trượt nhân 0,70, làm tròn gần nhất và 0,5 làm tròn lên. HP giới hạn 0–500, không hồi ở P0.

| Vũ khí | Băng | Dự trữ | Reload | Thân | Đầu | Chắn | Phát/s |
|---|---:|---:|---:|---:|---:|---:|---:|
| AR | 30 | 90 | 2,2 s | 32 | 48 | 20 | 8 |
| Pistol | 15 | vô hạn | 1,3 s | 25 | 40 | 2 | 4 |

- AMO-01: phát hợp lệ trừ một viên; băng rỗng không tự reload.
- AMO-02/03: reload chuyển lượng nhỏ hơn giữa phần thiếu và reserve; đổi súng hủy reload; Pistol nạp đầy, reserve vô hạn.
- AMO-04/05: sau 5 giây không bắn, AR hồi 15 reserve mỗi 10 giây, lần đầu ở giây 15; không tự nạp băng.

## Bản đồ, HUD và mạng

- MAP-01..03: nhà kho đối xứng, spawn không nhìn thẳng nhau, hai tuyến độc lập, khoảng chuyển tuyến 12–15 stud, cover giao tranh phải phá được.
- HUD-01..04: HP/slide, ammo/reload, cover warning/hit marker, score/timer/capture/result.
- NET-01: request có `roundId` và sequence theo người chơi; loại trùng, cũ và sai trạng thái.
- NET-02: server quyết định raycast, slide, HP, durability, ammo và kết quả.
- NET-03: server phát trạng thái xác nhận; client sửa prediction sai.

## Nghiệm thu

Phải đạt T01–T18 trong DOCX và:

- NFR-01: ít nhất 95% frame ≤ 33,3 ms qua 10 hiệp trên hai máy thử.
- NFR-02: với RTT 100 ms, ít nhất 95/100 lần vỡ chắn hiển thị cả hai client trong 250 ms sau xác nhận server.
- NFR-03: sau 20 hiệp liên tiếp không còn timer cũ tác động hiệp mới.

Chi tiết setup và expected result của T01–T18 được giữ nguyên trong DOCX; `docs/Testing.md` ánh xạ chúng vào kế hoạch test.

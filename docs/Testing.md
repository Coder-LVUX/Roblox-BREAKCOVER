# Chiến lược kiểm thử

## Tầng kiểm thử

1. Pure module tests: config, schema, transition, lifecycle; không cần map.
2. Server integration: request → domain mutation → snapshot bằng test arena.
3. Studio acceptance: hai client, T01–T18.
4. NFR/playtest: RTT 100 ms, 10/20 hiệp và thu số liệu.

`tests.project.json` tạo place riêng, map `src/shared` vào ReplicatedStorage và `tests` vào ServerScriptService. `tests/TestRunner.server.luau` chạy spec và phát lỗi nếu có assertion thất bại. Đây là harness nhỏ cho foundation; có thể chuyển sang TestEZ khi package management được chấp thuận.

## Test foundation

- Config validation: giá trị hiện tại hợp lệ và table cấp cao bị freeze.
- Config consistency: AR/Pistol, HP, slide và cover khớp SRS.
- Network validation: payload đúng được nhận; sai protocol/schema/action bị từ chối.
- Lifecycle: dependency order, tất cả Init trước Start, Destroy đảo thứ tự, phát hiện vòng tròn.
- Transition: các transition SRS xác nhận và một số transition cấm.
- Token bucket: giới hạn burst và hồi token bằng clock tiêm vào.
- Server foundation: lifecycle thật tạo đủ năm RemoteEvent, mở round scope và chạy cleanup khi hủy.
- Match rules: timeout so HP, hòa khi bằng HP, first-to-3, giới hạn 5 hiệp và hòa trận theo điểm.
- Combat rules: Fire payload, nhịp bắn, giảm damage khi slide và reload transfer.

## Chạy

```powershell
rojo build tests.project.json --output BREAKCOVER-tests.rbxlx
```

Mở file bằng Roblox Studio và chạy server; xem `[TEST PASS]`/`[TEST FAIL]` trong Output. Build thành công không đồng nghĩa test runtime pass. Không báo test pass nếu chỉ build.

## Nghiệm thu P0

T01–T18 giữ expected result trong DOCX. Khi triển khai gameplay, mỗi test phải ghi build ID, config hash/phiên bản, số client, network emulation, kết quả và lỗi tái hiện. NFR-01 dùng MicroProfiler/Developer Console; NFR-02 đo timestamp server confirmation đến render; NFR-03 chạy 20 hiệp không tái sử dụng timer cũ.

# BREAKCOVER Tasks

## Giai đoạn 0 — Foundation

- [x] Audit source, Rojo, dependency, encoding và Git.
- [x] Chuẩn hóa tài liệu UTF-8 và đường dẫn.
- [x] Tạo tài liệu kiến trúc, network, map, state và testing.
- [x] Tách config P0, freeze và validation.
- [x] Định nghĩa shared types và service lifecycle.
- [x] Định nghĩa remote metadata và payload validator nền tảng.
- [x] Tạo pure transition rules và foundation tests.
- [ ] Chạy runtime tests trong Roblox Studio.
- [x] Cài/khôi phục Rojo 7.8.0 và build main/test place.
- [x] Khóa StyLua 2.7.0, Selene 0.33.0 và chạy static analysis.

## Giai đoạn 1 — Server foundation

- [x] Bootstrap `ConfigValidator` và `ServiceRunner` trên server.
- [x] Implement remote creation/gateway và per-player rate limiter.
- [x] Implement authoritative player/match state stores.
- [x] Implement round generation/cancellation cleanup.
- [x] Chốt Fire payload (`aimPoint`), timestamp tolerance 2 giây và StateSync theo transition/action.

## Giai đoạn 2 trở đi

- [x] Implement match lifecycle và capture theo MAT-01–08 ở tầng server.
- [x] Implement spawn side swap bằng tag `BC_Spawn`.
- [x] Implement countdown, round timer, timeout/HP, round result và match result.
- [x] Implement capture mở ở giây 60, giữ 8 giây và contested reset.
- [ ] Chạy runtime acceptance T01, T12–T14 trong Roblox Studio với map marker thật.
- [x] Implement AR/Pistol, ammo, reload, reserve regeneration, damage và server raycast.
- [x] Implement client fire/reload/equip input và đồng bộ Health/Ammo HUD cơ bản.
- [ ] Chạy runtime acceptance T04, T08–T11, T15 và T18 trong Roblox Studio.
- [ ] Cover/peek/destruction.
- [ ] Slide validation/movement.
- [ ] Map integration, HUD binding và T01–T18.

## Audit Giai đoạn 0–3

- [x] Chặn spectator gửi action, nhận damage hoặc làm sai kết quả hiệp.
- [x] Khóa character thật trong countdown/result và đồng bộ Humanoid HP.
- [x] Hủy countdown/round an toàn khi thiếu spawn hoặc character.
- [x] Promote người chờ khi participant rời và tự quay về Waiting sau match result.
- [x] Coalesce StateSync và thêm ActionFeedback.
- [x] Nối waiting/countdown/timer/result/reload progress vào client presentation.
- [x] Thu hẹp Lobby/Loadout mock về đúng Warehouse, AR và Pistol P0.
- [ ] Chạy runtime regression bằng Roblox Studio với 2–3 client và map marker thật.

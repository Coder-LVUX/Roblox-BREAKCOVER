# Coding Standards

## Luau

- Mọi file `.luau` bắt đầu bằng `--!strict`.
- Tên type/module/class: `PascalCase`; hàm/biến: `camelCase`; constant cục bộ: `UPPER_SNAKE_CASE` khi thực sự bất biến.
- API public phải có type annotation. Tránh `any`; chỉ dùng ở ranh giới runtime validation và ghi rõ lý do.
- Gameplay constant chỉ nằm trong `src/shared/Config`; UI layout/color có thể ở module presentation.
- Config phải validate trước khi service init và phải immutable.
- Không yield trong `Init`; không tạo loop trước `Start`.

## Module và dependency

- Một module có một trách nhiệm domain rõ ràng.
- Không require ngược từ shared sang server/client hoặc từ server sang client.
- Service dependency khai báo bằng tên và lấy qua lifecycle context.
- Không dùng singleton state ngầm trong module shared.
- Remote handler không chứa gameplay rule; nó validate transport rồi gọi domain service.

## Tài nguyên

- Mọi `RBXScriptConnection` phải có owner và được disconnect trong `Destroy`.
- Timer/loop phải có cancellation hoặc kiểm tra generation/round ID.
- Không tin instance, position, hit result hoặc resource count từ client.

## Format và lint

StyLua dùng `stylua.toml`; Selene dùng `selene.toml`. UTF-8, LF và tab theo config. Trước review chạy format check, lint, Rojo build và test khả dụng.

## Review checklist

- Có trace tới mã yêu cầu SRS hay không?
- Có hardcode gameplay mới không?
- Server có xác minh mọi mutation authoritative không?
- Có cleanup và test đường lỗi không?
- Có tạo dependency vòng tròn hoặc API client/server lệch type không?

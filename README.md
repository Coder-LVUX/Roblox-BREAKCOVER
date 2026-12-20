# BREAKCOVER

BREAKCOVER là game bắn súng góc nhìn thứ ba 1v1 trên Roblox. Bản chơi thử P0 tập trung vào vòng lặp núp, ló bắn, phá vật chắn và trượt đổi vị trí.

## Tài liệu

- Đặc tả gốc: [docs/BREAKCOVER_SRS_v0.1.docx](docs/BREAKCOVER_SRS_v0.1.docx)
- Bản tra cứu SRS: [docs/SRS.md](docs/SRS.md)
- Kiến trúc: [docs/Architecture.md](docs/Architecture.md)
- Hợp đồng mạng: [docs/NetworkContract.md](docs/NetworkContract.md)
- Đặc tả bản đồ: [docs/MapSpecification.md](docs/MapSpecification.md)
- Chuẩn mã nguồn: [docs/CodingStandards.md](docs/CodingStandards.md)
- Máy trạng thái: [docs/StateMachine.md](docs/StateMachine.md)
- Kiểm thử: [docs/Testing.md](docs/Testing.md)
- Kế hoạch công việc: [TASKS.md](TASKS.md)

Tài liệu DOCX là nguồn nghiệp vụ gốc. `docs/SRS.md` là bản tra cứu phục vụ phát triển; khi có khác biệt phải ưu tiên DOCX và cập nhật bản Markdown.

## Cấu trúc

```text
src/client/   Input, camera, UI, animation và hiệu ứng
src/server/   Trạng thái chuẩn, validation và luật gameplay
src/shared/   Config, type, network contract và logic thuần dùng chung
tests/        Kiểm thử nền tảng chạy trong Roblox Studio
```

## Công cụ

Yêu cầu Roblox Studio và Rokit. Cài toolchain đã khóa phiên bản:

```powershell
rokit install
rojo --version
```

Build place và place kiểm thử:

```powershell
rojo build default.project.json --output BREAKCOVER.rbxlx
rojo build tests.project.json --output BREAKCOVER-tests.rbxlx
```

Nếu StyLua và Selene đã được cài:

```powershell
stylua --check src tests
selene src tests
```

Không commit file `.rbxlx` sinh ra từ build. Không đưa bí mật hoặc khóa API vào repository.

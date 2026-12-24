<div align="center">

# ☕ Mộc Market — Quản lý bán đồ uống và đặt món bằng QR

**Quét mã QR → chọn món → quán xác nhận → thu tiền → báo cáo doanh thu**

![.NET](https://img.shields.io/badge/.NET-8.0-512BD4?logo=dotnet&logoColor=white)
![ASP.NET Core MVC](https://img.shields.io/badge/ASP.NET%20Core-MVC-512BD4)
![EF Core](https://img.shields.io/badge/EF%20Core-8.0-512BD4)
![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927)
![SignalR](https://img.shields.io/badge/SignalR-Realtime-512BD4)

</div>

## 📌 Mục lục

- [Website này là gì](#-website-này-là-gì)
- [Bài toán](#-bài-toán)
- [Tính năng](#-tính-năng)
- [Luồng đơn hàng](#-luồng-đơn-hàng)
- [Phân quyền](#-phân-quyền)
- [Kiến trúc và công nghệ](#-kiến-trúc-và-công-nghệ)
- [Cơ sở dữ liệu](#-cơ-sở-dữ-liệu)
- [Quyết định thiết kế](#-quyết-định-thiết-kế)
- [Cài đặt và chạy](#-cài-đặt-và-chạy)
- [Bảo mật](#-bảo-mật)
- [Hạn chế và hướng phát triển](#-hạn-chế-và-hướng-phát-triển)

## ☕ Website này là gì

Mộc Market vừa là **trang đặt món cho khách** vừa là **hệ thống quản lý nội bộ** cho quán đồ uống.

| Nhìn nhanh | |
|---|---|
| Loại ứng dụng | ASP.NET Core 8 MVC, giao diện Razor |
| Người dùng | Khách, Nhân viên, Quản lý |
| Giá trị cốt lõi | Theo dõi mỗi đơn từ lúc đặt đến lúc thu tiền |
| Quy mô | 13 controller, 7 bảng dữ liệu |

## 🎯 Bài toán

Quán đồ uống ghi món bằng miệng hoặc giấy dễ sai món, nhầm bàn, sót đơn, và khó đối chiếu tiền cuối ngày.

| Vấn đề | Giải pháp |
|---|---|
| Khách chờ nhân viên ghi món | Quét QR và tự chọn món |
| Sai món, nhầm bàn | Đơn lưu món, số lượng và số bàn khách nhập |
| Không rõ tiến độ, thanh toán | Trạng thái đơn và trạng thái thanh toán riêng |
| Cộng doanh thu thủ công | Ca làm việc và báo cáo tự tổng hợp |

## ✨ Tính năng

| Vai trò | Chức năng |
|---|---|
| **Khách** (không cần tài khoản) | Xem thực đơn, giỏ hàng, đặt món (tại quán, mang đi, giao hàng), tra cứu đơn bằng mã đơn và số điện thoại |
| **Nhân viên** (`Staff`) | Đăng ký chờ duyệt, mở/đóng ca, lập phiếu tại quầy, xử lý đơn QR và đơn của mình, xem tổng quan |
| **Quản lý** (`Admin`) | Toàn bộ hóa đơn, đồ uống, loại, nhân viên, mã QR bàn, báo cáo (Excel, PDF, PNG), hướng dẫn sao lưu |

**Tích hợp:** mã QR (QRCoder), VietQR, Cloudinary (ảnh món), Telegram (thông báo đơn), SignalR (cập nhật thời gian thực), Leaflet và OpenStreetMap (theo dõi giao hàng), webhook giao hàng GHN.

## 🔄 Luồng đơn hàng

```mermaid
flowchart LR
A["Khách quét QR"] --> B["Chọn món, gửi đơn<br/>Pending"]
B --> C["Quán xác nhận<br/>Confirmed"]
C --> D["Giao món, thu tiền<br/>Completed"]
B --> X["Cancelled<br/>(bắt buộc có lý do)"]
C --> X
```
- Không thể chuyển thẳng từ chờ xác nhận sang hoàn tất đối với đơn khách đặt.
- Đơn chuyển khoản phải được xác nhận đã nhận tiền trước khi hoàn tất.
- Đơn giao hàng có thêm trạng thái giao: chờ lấy → đã lấy → đang giao → đã giao.

### Thanh toán và giao hàng

```mermaid
flowchart TD
A["Khách chọn cách thanh toán"] --> B{"Chuyển khoản?"}
B -- Có --> C["Hiện mã VietQR theo mã đơn"]
C --> D["Quán đối chiếu, bấm Đã nhận tiền"]
B -- Không --> E["Thu tiền mặt"]
D --> F["Paid"]
E --> F
```

```mermaid
flowchart LR
A["Đơn giao đã xác nhận"] --> B["AwaitingPickup<br/>báo Telegram"]
B --> C["PickedUp"]
C --> D["InTransit<br/>chia sẻ vị trí"]
D --> E["Delivered → Completed"]
```

Giao hàng nhận địa chỉ tại TP.HCM, Đồng Nai, Bình Dương và trong bán kính 20 km quanh quán.
### Ca làm việc

Mỗi nhân viên chỉ có một ca đang mở. Khi đóng ca, hệ thống tính **tiền dự kiến = tiền đầu ca + đơn tiền mặt đã thanh toán của ca**, để đối chiếu với tiền đếm thực tế.

## 🔐 Phân quyền

| Chức năng | Khách | Nhân viên | Quản lý |
|---|:---:|:---:|:---:|
| Xem thực đơn, đặt món, tra cứu đơn | ✅ | ✅ | ✅ |
| Tổng quan | – | ✅ (đơn của mình và đơn QR) | ✅ |
| Hóa đơn | – | ✅ (đơn của mình và đơn QR) | ✅ (tất cả) |
| Ca làm việc | – | ✅ | ✅ |
| Đồ uống, loại đồ uống | – | – | ✅ |
| Nhân viên, mã QR bàn | – | – | ✅ |
| Báo cáo, sao lưu | – | – | ✅ |

## 🏗️ Kiến trúc và công nghệ

```mermaid
flowchart TB
UI["Trình duyệt<br/>Razor + JavaScript"] --> CT["Controllers"]
CT --> SV["Services"]
CT --> DB[("SQL Server<br/>EF Core 8")]
SV --> DB
CT --> HUB["SignalR"]
HUB --> UI
SV --> EXT["Cloudinary · Telegram · GHN"]
```

Mô hình ASP.NET Core MVC: `Controllers` điều phối, `Services` chứa nghiệp vụ, `Data` và `Models` làm việc với SQL Server.

Cơ sở dữ liệu quản lý theo hướng **Database-First** bằng script SQL, gồm 7 bảng: `StaffUsers`, `PasswordResetTokens`, `Categories`, `Products`, `Orders`, `OrderItems`, `SalesShifts`.

```
├── Controllers/    Xử lý request và phân quyền
├── Services/       Nghiệp vụ (đơn hàng, báo cáo, Telegram, ảnh…)
├── Models/         Thực thể và view model
├── Data/           StoreDbContext
├── Hubs/           SignalR
├── Views/ wwwroot/ Giao diện
└── Database/       Script tạo CSDL và dữ liệu demo
```

## 🗄️ Cơ sở dữ liệu

```mermaid
erDiagram
Categories ||--o{ Products : "gồm"
Orders ||--|{ OrderItems : "gồm"
Products ||--o{ OrderItems : "được đặt"
StaffUsers |o--o{ Orders : "xử lý"
StaffUsers ||--o{ SalesShifts : "làm"
SalesShifts |o--o{ Orders : "ghi nhận"
StaffUsers ||--o{ PasswordResetTokens : "yêu cầu"
```

## 🧭 Quyết định thiết kế

| Quyết định | Lý do | Đánh đổi |
|---|---|---|
| Database-First bằng script SQL | Kiểm soát trực tiếp cấu trúc bảng | Phải cập nhật cả script lẫn entity |
| Xác nhận chuyển khoản thủ công | Đơn giản, không phí cổng thanh toán | Cần người đối chiếu |
| Luật trạng thái đơn đặt ở `OrderWorkflow` | Gom một chỗ, dễ kiểm thử | Controller phải gọi đúng nơi |
| Lưu tên và giá món trong chi tiết đơn | Đổi giá sau này không ảnh hưởng đơn cũ | Dữ liệu lặp lại |

## 🚀 Cài đặt và chạy

**Yêu cầu:** .NET 8 SDK, SQL Server và SSMS.

1. Sửa `ConnectionStrings:DefaultConnection` trong `appsettings.json` cho đúng máy bạn.
2. Trong SSMS, chạy `Database/01_CreateStore.sql`. Muốn có dữ liệu mẫu để demo thì chạy thêm `Database/03_DemoData.sql`.
3. Tạo tài khoản quản lý đầu tiên (chỉ khi database chưa có tài khoản):

```powershell
dotnet user-secrets set "BootstrapAdmin:UserName" "admin"
dotnet user-secrets set "BootstrapAdmin:Password" "<mật-khẩu-mạnh>"
dotnet user-secrets set "BootstrapAdmin:FullName" "Quản lý cửa hàng"
```

4. Chạy ứng dụng:

```powershell
dotnet run --project DuanNet.csproj
```

Mở `http://localhost:5214`. Trang đăng nhập nội bộ là `/Auth/Login`.

### Cấu hình tùy chọn

| Khóa | Dùng cho |
|---|---|
| `Payment:BankCode`, `AccountNumber`, `AccountName` | QR chuyển khoản |
| `Cloudinary:CloudName`, `ApiKey`, `ApiSecret` | Lưu ảnh món (không có thì lưu cục bộ) |
| `Telegram:BotToken`, `ChatId` | Thông báo đơn |
| `Smtp:*` | Email quên mật khẩu |
| `Tables:Count` | Số bàn (mặc định 10) |
| `PublicBaseUrl` | Địa chỉ công khai ghi trong mã QR |

Đặt giá trị bí mật bằng `dotnet user-secrets` hoặc biến môi trường dạng `Section__Key`, không ghi vào Git.

### Cho điện thoại quét QR

```powershell
cloudflared tunnel --url http://localhost:5214
```

Đặt link nhận được vào `PublicBaseUrl` rồi khởi động lại ứng dụng.

## 🛡️ Bảo mật

- Cookie đăng nhập `HttpOnly`, mật khẩu được băm bằng `PasswordHasher`.
- Phân quyền theo vai trò `Admin` và `Staff`; nhân viên chỉ thấy đơn của mình và đơn QR.
- Chống giả mạo request (anti-forgery) ở các form thay đổi dữ liệu.
- Giới hạn tần suất cho đăng nhập, đăng ký, đặt món, đặt lại mật khẩu và tra cứu đơn.
- Tài khoản bị khóa hoặc chưa duyệt sẽ bị đăng xuất.

## 🗺️ Hạn chế và hướng phát triển

| Chưa làm được | Quán đang xử lý thế nào | Hướng phát triển |
|---------------|-------------------------|------------------|
| Chưa tự nhận biết tiền chuyển khoản | Nhân viên kiểm tra app ngân hàng rồi bấm **Đã nhận tiền** | Tích hợp webhook ngân hàng |
| Mã QR các bàn cùng mở một trang thực đơn | Khách tự nhập số bàn khi đặt | Mã riêng từng bàn, tự điền số bàn |
| Chưa có sơ đồ trạng thái bàn | Nhân viên mở chi tiết đơn để kiểm tra bàn và thanh toán | Màn hình sơ đồ bàn: trống, đang phục vụ, đã trả tiền |
| Chưa có vai trò shipper riêng | Nhân viên quán tự giao, dùng tài khoản nhân viên để cập nhật đơn | Tài khoản và màn hình riêng cho shipper |
| Khoảng cách giao tính theo đường chim bay | Quán chỉ nhận đơn trong bán kính 20 km | Tính quãng đường và phí ship theo đường đi thực tế |
| Chưa đối chiếu địa chỉ với tỉnh, thành đã chọn | Hệ thống xét khoảng cách từ địa chỉ tới quán | Lấy tỉnh, thành tự động từ bản đồ |
| Vận đơn GHN đang chạy chế độ demo | Nhân viên quán tự giao hàng | Kết nối tài khoản GHN thật |
| Chưa quản lý kho nguyên liệu | Theo dõi kho ngoài hệ thống, bật **Tạm hết** khi hết món | Thêm nhập hàng và tồn kho |
| Sao lưu làm thủ công | Quản lý sao lưu bằng SSMS | Sao lưu tự động theo lịch |


## 👥 Thành viên nhóm

| Họ tên                | MSSV            | Phụ trách                                       |
|-----------------------|-----------------|-------------------------------------------------|
| Hoàng Cổ Thiên Minh   | TB01995         | Thành viên  – Code chính                        |
| Lý Hoàng Phúc         | TB01915         | Trưởng nhóm – Viết báo cáo, làm slide           |
| Võ Quốc Thiện         | TB02191         | Thành viên  – Cùng trưởng nhóm viết báo cáo     |
| Nguyễn Lê Tuấn Kiệt   | TB02002         | Thành viên  – Làm giao diện, tìm lỗi và báo lỗi |
| Nguyễn Toàn Thắng     | TB02077         | Thành viên  – Quản lý loại đồ uống (CRUD)       |


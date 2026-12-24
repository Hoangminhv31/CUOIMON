-- Gán ảnh đúng theo tên món (đã đối chiếu từng ảnh bằng mắt). Chạy sau 01_CreateStore.sql.
-- Ảnh nằm ở wwwroot/images/menu/. Có thể chạy lại nhiều lần.
USE DuanNetDb;
GO

-- Bước 0: sao lưu ảnh hiện tại của mọi món (để khôi phục nếu cần)
IF OBJECT_ID(N'dbo.ProductImageBackup', N'U') IS NULL
    CREATE TABLE dbo.ProductImageBackup (BackupId INT IDENTITY(1,1) PRIMARY KEY, ProductId INT NOT NULL, Name NVARCHAR(140) NOT NULL, OldImageUrl NVARCHAR(500) NULL, BackedUpAt DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME());
GO
INSERT INTO dbo.ProductImageBackup(ProductId, Name, OldImageUrl)
SELECT ProductId, Name, ImageUrl FROM dbo.Products;
GO

-- Bước 1: xóa TOÀN BỘ đường dẫn ảnh cũ (ảnh cũ có thể bị lẫn tên/hình). Món nào chưa có ảnh đúng sẽ hiện icon mặc định, không hiện ảnh sai.
UPDATE dbo.Products SET ImageUrl = NULL;
GO

-- Bước 2: gán ảnh theo tên món (68 món có ảnh; chỉ còn Trà vải hoa hồng chưa có ảnh)
UPDATE p SET p.ImageUrl = v.ImageUrl
FROM dbo.Products p
INNER JOIN (VALUES
    (N'Bánh flan caramel', N'/images/menu/banh-flan-caramel.webp'),
    (N'Trà tắc xí muội', N'/images/menu/tra-tac-xi-muoi.webp'),
    (N'Sinh tố xoài', N'/images/menu/sinh-to-xoai.webp'),
    (N'Sinh tố dâu', N'/images/menu/sinh-to-dau.webp'),
    (N'Trà sữa truyền thống', N'/images/menu/tra-sua-truyen-thong.webp'),
    (N'Bạc xỉu', N'/images/menu/bac-xiu.webp'),
    (N'Sinh tố bơ', N'/images/menu/sinh-to-bo.webp'),
    (N'Phở gà', N'/images/menu/pho-ga.webp'),
    (N'Trà dâu tây', N'/images/menu/tra-dau-tay.webp'),
    (N'Trà sữa trân châu đường đen', N'/images/menu/tra-sua-tran-chau-duong-den.webp'),
    (N'Trà sữa matcha', N'/images/menu/tra-sua-matcha.webp'),
    (N'Cheesecake dâu', N'/images/menu/cheesecake-dau.webp'),
    (N'Trà chanh mật ong', N'/images/menu/tra-chanh-mat-ong.webp'),
    (N'Americano', N'/images/menu/americano.webp'),
    (N'Trà vải', N'/images/menu/tra-vai.webp'),
    (N'Sinh tố chuối cacao', N'/images/menu/sinh-to-chuoi-cacao.webp'),
    (N'Tiramisu', N'/images/menu/tiramisu.webp'),
    (N'Bánh chuối nướng', N'/images/menu/banh-chuoi-nuong.webp'),
    (N'Nước ép thơm', N'/images/menu/nuoc-ep-thom.webp'),
    (N'Nước cam tươi', N'/images/menu/nuoc-cam-tuoi.webp'),
    (N'Nước ép ổi', N'/images/menu/nuoc-ep-oi.webp'),
    (N'Nước ép dưa hấu', N'/images/menu/nuoc-ep-dua-hau.webp'),
    (N'Bánh sừng bò', N'/images/menu/banh-sung-bo.webp'),
    (N'Trà mãng cầu', N'/images/menu/tra-mang-cau.webp'),
    (N'Brownie chocolate', N'/images/menu/brownie-chocolate.webp'),
    (N'Cá viên chiên', N'/images/menu/ca-vien-chien.webp'),
    (N'Trà đào cam sả', N'/images/menu/tra-dao-cam-sa.webp'),
    (N'Mì xào bò', N'/images/menu/mi-xao-bo.webp'),
    (N'Nui xào bò', N'/images/menu/nui-xao-bo.webp'),
    (N'Bún bò Huế', N'/images/menu/bun-bo-hue.webp'),
    (N'Mì Quảng gà', N'/images/menu/mi-quang-ga.webp'),
    (N'Bánh mì thịt nướng', N'/images/menu/banh-mi-thit-nuong.webp'),
    (N'Bánh pancake mật ong', N'/images/menu/banh-pancake-mat-ong.webp'),
    (N'Bánh mì gà xé', N'/images/menu/banh-mi-ga-xe.webp'),
    (N'Chả giò chiên', N'/images/menu/cha-gio-chien.webp'),
    (N'Caramel macchiato', N'/images/menu/caramel-macchiato.webp'),
    (N'Cơm chiên trứng', N'/images/menu/com-chien-trung.webp'),
    (N'Khoai tây chiên', N'/images/menu/khoai-tay-chien.webp'),
    (N'Cơm gà xối mỡ', N'/images/menu/com-ga-xoi-mo.webp'),
    (N'Cà phê sữa đá', N'/images/menu/ca-phe-sua-da.webp'),
    (N'Cơm bò lúc lắc', N'/images/menu/com-bo-luc-lac.webp'),
    (N'Bún chả Hà Nội', N'/images/menu/bun-cha-ha-noi.webp'),
    (N'Cappuccino', N'/images/menu/cappuccino.webp'),
    (N'Gà viên chiên', N'/images/menu/ga-vien-chien.webp'),
    (N'Xúc xích nướng', N'/images/menu/xuc-xich-nuong.webp'),
    (N'Mì xào hải sản', N'/images/menu/mi-xao-hai-san.webp'),
    (N'Khoai lang kén', N'/images/menu/khoai-lang-ken.webp'),
    (N'Bún thịt nướng', N'/images/menu/bun-thit-nuong.webp'),
    (N'Mocha', N'/images/menu/mocha.webp'),
    (N'Cơm chiên hải sản', N'/images/menu/com-chien-hai-san.webp'),
    (N'Bún riêu cua', N'/images/menu/bun-rieu-cua.webp'),
    (N'Hủ tiếu Nam Vang', N'/images/menu/hu-tieu-nam-vang.webp'),
    (N'Cà phê đen đá', N'/images/menu/ca-phe-den-da.webp'),
    (N'Cà phê dừa', N'/images/menu/ca-phe-dua.webp'),
    (N'Cà phê đen nóng', N'/images/menu/ca-phe-den-nong.webp'),
    (N'Bắp xào bơ', N'/images/menu/bap-xao-bo.webp'),
    (N'Cà phê muối', N'/images/menu/ca-phe-muoi.webp'),
    (N'Mì Ý sốt bò bằm', N'/images/menu/mi-y-sot-bo-bam.webp'),
    (N'Phở bò tái', N'/images/menu/pho-bo-tai.webp'),
    (N'Phô mai que', N'/images/menu/pho-mai-que.webp'),
    (N'Espresso tonic', N'/images/menu/espresso-tonic.webp'),
    (N'Latte', N'/images/menu/latte.webp'),
    (N'Gỏi cuốn tôm thịt', N'/images/menu/goi-cuon-tom-thit.webp'),
    (N'Bánh tráng trộn', N'/images/menu/banh-trang-tron.webp'),
    (N'Bánh mì que pate', N'/images/menu/banh-mi-que-pate.webp'),
    (N'Cơm tấm sườn bì chả', N'/images/menu/com-tam-suon-bi-cha.webp'),
    (N'Khoai tây lắc phô mai', N'/images/menu/khoai-tay-lac-pho-mai.webp'),
    (N'Salad gà', N'/images/menu/salad-ga.webp')
) AS v(Name, ImageUrl) ON LTRIM(RTRIM(p.Name)) COLLATE Vietnamese_100_CI_AS = v.Name COLLATE Vietnamese_100_CI_AS;

PRINT CONCAT(N'Đã gán ảnh cho ', @@ROWCOUNT, N' dòng (mong đợi 68).');
GO

-- Kiểm tra 1: toàn bộ món và ảnh đang gán (đối chiếu tên với tên file)
SELECT ProductId, Name, ImageUrl FROM dbo.Products ORDER BY Name;

-- Kiểm tra 2: món có ảnh KHÔNG thuộc bộ /images/menu/ (ảnh cũ upload tay/Cloudinary - có thể sai)
SELECT ProductId, Name, ImageUrl FROM dbo.Products
WHERE ImageUrl IS NOT NULL AND ImageUrl NOT LIKE N'/images/menu/%' ORDER BY Name;
GO
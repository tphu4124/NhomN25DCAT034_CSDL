# Đồ án Cơ sở dữ liệu 

Đồ án môn Cơ sở dữ liệu của **nhóm N25DCAT034** gồm hai phần: thiết kế và khai thác cơ sở dữ liệu quan hệ; nghiên cứu kỹ thuật lập trình SQL và xây dựng chương trình demo.

## Phần 1 – Quản lý chuỗi cửa hàng trà sữa

- Thiết kế sơ đồ ERD.
- Chuyển ERD sang mô hình quan hệ.
- Triển khai cơ sở dữ liệu trên SQL Server.
- Thêm dữ liệu và thực hiện các truy vấn SQL.
- Phân tích phụ thuộc hàm và chuẩn hóa mô hình quan hệ đến 3NF.

## Phần 2 – Chapter 10: Introduction to SQL Programming Techniques

- Tìm hiểu Chương 10 - Introduction to SQL Programming Techniques 
- Viết báo cáo và xây dựng slide thuyết trình.
- Xây dựng chương trình demo quản lý nhân viên bằng C++, kết nối SQL Server thông qua ODBC.
- Thực nghiệm và minh họa kết quả bằng video demo.

## Công nghệ sử dụng

- C++17
- Microsoft SQL Server 2022
- T-SQL
- ODBC Driver 18
- PowerShell

## Cấu trúc Repository

```text
.
├── README.md
├── Phan 1/
│   ├── 02_ERD.png
│   ├── 03_MoHinhQuanHe.png
│   ├── 04_Tao_DATABASE.sql
│   ├── 05_Them_DATA.sql
│   ├── 06_Truy_Van.sql
│   └── BaoCao_Phan1.pdf
└── Phan 2/
    ├── Bao_cao_SQL_nhomN25DCAT034.pdf
    ├── Chuong10_nhomN25DCAT034.pptx
    ├── Video_DEMO_nhomN25DCAT034.mp4
    └── Demo_nhomN25DCAT034/
        ├── Ketqua/
        │   ├── Database_Diagrams.PNG
        │   ├── full_database_before.PNG
        │   ├── Ketqua_Demo_cmd.txt
        │   └── saukhichaydemo.PNG
        └── Source_code/
            ├── bin/
            │   └── EmployeeDemo.exe
            ├── BAT_DAU.cmd
            ├── build.ps1
            ├── EmployeeDemo.cpp
            ├── run_demo.ps1
            └── setup_sqlserver.sql
```

Dự án được thực hiện nhằm mục đích học tập và nghiên cứu.

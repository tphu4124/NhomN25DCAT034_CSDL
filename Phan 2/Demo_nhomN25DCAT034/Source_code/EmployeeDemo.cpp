#include <windows.h>
#include <sql.h>
#include <sqlext.h>
#include <iostream>
#include <string>
using namespace std;

SQLHENV env = SQL_NULL_HENV;
SQLHDBC db = SQL_NULL_HDBC;

void loi(SQLSMALLINT type, SQLHANDLE handle) {
    SQLCHAR state[6], message[512];
    SQLINTEGER code;
    SQLSMALLINT length;
    if (SQLGetDiagRecA(type, handle, 1, state, &code, message, sizeof(message), &length) == SQL_SUCCESS)
        cout << "SQLSTATE: " << state << " | " << message << '\n';
}

bool ketNoi() {
    SQLAllocHandle(SQL_HANDLE_ENV, SQL_NULL_HANDLE, &env);
    SQLSetEnvAttr(env, SQL_ATTR_ODBC_VERSION, (SQLPOINTER)SQL_OV_ODBC3, 0);
    SQLAllocHandle(SQL_HANDLE_DBC, env, &db);

    string server = ".";
    if (getenv("DB_SERVER")) server = getenv("DB_SERVER");
    string database = "sql_programming_demo_nhomN25DCAT034";
    string driver = "ODBC Driver 18 for SQL Server";
    string trust = "yes";
    if (getenv("DB_DATABASE")) database = getenv("DB_DATABASE");
    if (getenv("DB_DRIVER")) driver = getenv("DB_DRIVER");
    if (getenv("DB_TRUST_CERT")) trust = getenv("DB_TRUST_CERT");

    string conn = "DRIVER={" + driver + "};SERVER=" + server +
                  ";DATABASE=" + database +
                  ";Trusted_Connection=Yes;Encrypt=Yes;TrustServerCertificate=" + trust + ";";
    SQLRETURN rc = SQLDriverConnectA(db, nullptr, (SQLCHAR*)conn.c_str(),
                                    SQL_NTS, nullptr, 0, nullptr, SQL_DRIVER_NOPROMPT);
    if (!SQL_SUCCEEDED(rc)) {
        loi(SQL_HANDLE_DBC, db);
        return false;
    }
    cout << "Ket noi SQL Server thanh cong!\n";
    return true;
}

string tenTiengViet(SQLHSTMT stmt) {
    SQLWCHAR name[128] = {};
    SQLLEN size = 0;
    SQLRETURN rc = SQLGetData(stmt, 2, SQL_C_WCHAR, name, sizeof(name), &size);
    if (!SQL_SUCCEEDED(rc) || size == SQL_NULL_DATA) return "";
    int count = (int)(size / sizeof(SQLWCHAR));
    if (count > 127) count = 127;
    int bytes = WideCharToMultiByte(CP_UTF8, 0, (wchar_t*)name, count, nullptr, 0, nullptr, nullptr);
    if (bytes <= 0) return "";
    string result(bytes, '\0');
    WideCharToMultiByte(CP_UTF8, 0, (wchar_t*)name, count, &result[0], bytes, nullptr, nullptr);
    return result;
}

void hienThi(SQLHSTMT stmt) {
    char id[32], salary[32], dept[16];
    SQLLEN length;
    int count = 0;
    while (SQLFetch(stmt) == SQL_SUCCESS) {
        SQLGetData(stmt, 1, SQL_C_CHAR, id, sizeof(id), &length);
        string name = tenTiengViet(stmt);
        SQLGetData(stmt, 3, SQL_C_CHAR, salary, sizeof(salary), &length);
        SQLGetData(stmt, 4, SQL_C_CHAR, dept, sizeof(dept), &length);
        cout << "Ma: " << id << " | Ten: " << name
             << " | Luong: " << salary << " | Phong: " << dept << '\n';
        count++;
    }
    cout << "So nhan vien: " << count << "\n";
}

void timNhanVien() {
    string id;
    cout << "Nhap MSSV: "; cin >> id;
    SQLHSTMT stmt;
    SQLAllocHandle(SQL_HANDLE_STMT, db, &stmt);
    SQLPrepareA(stmt, (SQLCHAR*)"SELECT Ssn,Lname,Salary,Dno FROM EMPLOYEE WHERE Ssn=?", SQL_NTS);
    SQLLEN len = SQL_NTS;
    SQLBindParameter(stmt, 1, SQL_PARAM_INPUT, SQL_C_CHAR, SQL_VARCHAR,
                     10, 0, (SQLPOINTER)id.c_str(), 0, &len);
    if (SQL_SUCCEEDED(SQLExecute(stmt))) hienThi(stmt);
    else loi(SQL_HANDLE_STMT, stmt);
    SQLFreeHandle(SQL_HANDLE_STMT, stmt);
}

void lietKe() {
    int phong;
    cout << "Nhap ma phong: "; cin >> phong;
    SQLHSTMT stmt;
    SQLAllocHandle(SQL_HANDLE_STMT, db, &stmt);
    SQLPrepareA(stmt, (SQLCHAR*)"SELECT Ssn,Lname,Salary,Dno FROM EMPLOYEE WHERE Dno=? ORDER BY Ssn", SQL_NTS);
    SQLLEN len = 0;
    SQLBindParameter(stmt, 1, SQL_PARAM_INPUT, SQL_C_LONG, SQL_INTEGER,
                     0, 0, &phong, 0, &len);
    if (SQL_SUCCEEDED(SQLExecute(stmt))) hienThi(stmt);
    else loi(SQL_HANDLE_STMT, stmt);
    SQLFreeHandle(SQL_HANDLE_STMT, stmt);
}

void tangLuong() {
    string id, amount;
    cout << "Nhap MSSV: "; cin >> id;
    cout << "So tien tang (vd 500.00): "; cin >> amount;
    SQLHSTMT stmt;
    SQLAllocHandle(SQL_HANDLE_STMT, db, &stmt);
    SQLPrepareA(stmt, (SQLCHAR*)"UPDATE EMPLOYEE SET Salary=Salary+? WHERE Ssn=?", SQL_NTS);
    SQLLEN len1 = SQL_NTS, len2 = SQL_NTS;
    SQLBindParameter(stmt, 1, SQL_PARAM_INPUT, SQL_C_CHAR, SQL_DECIMAL,
                     12, 2, (SQLPOINTER)amount.c_str(), 0, &len1);
    SQLBindParameter(stmt, 2, SQL_PARAM_INPUT, SQL_C_CHAR, SQL_VARCHAR,
                     10, 0, (SQLPOINTER)id.c_str(), 0, &len2);
    SQLRETURN rc = SQLExecute(stmt);
    if (SQL_SUCCEEDED(rc) || rc == SQL_NO_DATA) {
        SQLLEN count = 0;
        SQLRowCount(stmt, &count);
        cout << "So hang cap nhat: " << count << '\n';
    } else loi(SQL_HANDLE_STMT, stmt);
    SQLFreeHandle(SQL_HANDLE_STMT, stmt);
}

void goiProcedure() {
    int phong, affected = 0;
    string amount;
    cout << "Nhap ma phong: "; cin >> phong;
    cout << "So tien tang: "; cin >> amount;
    SQLHSTMT stmt;
    SQLAllocHandle(SQL_HANDLE_STMT, db, &stmt);
    SQLPrepareA(stmt, (SQLCHAR*)"{CALL dbo.RaiseDepartmentSalary(?,?,?)}", SQL_NTS);
    SQLLEN len1 = 0, len2 = SQL_NTS, len3 = 0;
    SQLBindParameter(stmt, 1, SQL_PARAM_INPUT, SQL_C_LONG, SQL_INTEGER,
                     0, 0, &phong, 0, &len1);
    SQLBindParameter(stmt, 2, SQL_PARAM_INPUT, SQL_C_CHAR, SQL_DECIMAL,
                     12, 2, (SQLPOINTER)amount.c_str(), 0, &len2);
    SQLBindParameter(stmt, 3, SQL_PARAM_OUTPUT, SQL_C_LONG, SQL_INTEGER,
                     0, 0, &affected, sizeof(affected), &len3);
    SQLRETURN rc = SQLExecute(stmt);
    if (SQL_SUCCEEDED(rc) || rc == SQL_NO_DATA) {
        while ((rc = SQLMoreResults(stmt)) != SQL_NO_DATA) {
            if (!SQL_SUCCEEDED(rc)) break;
        }
        if (rc == SQL_NO_DATA) cout << "So nhan vien duoc tang luong: " << affected << '\n';
        else loi(SQL_HANDLE_STMT, stmt);
    } else loi(SQL_HANDLE_STMT, stmt);
    SQLFreeHandle(SQL_HANDLE_STMT, stmt);
}

void thuLoiSQL() {
    SQLHSTMT stmt;
    SQLAllocHandle(SQL_HANDLE_STMT, db, &stmt);
    const char* wrong = "SELEC Ssn,Lname,Salary,Dno FROM EMPLOYEE";
    cout << "Cau SQL sai: " << wrong << '\n';
    if (!SQL_SUCCEEDED(SQLExecDirectA(stmt, (SQLCHAR*)wrong, SQL_NTS)))
        loi(SQL_HANDLE_STMT, stmt);
    SQLFreeHandle(SQL_HANDLE_STMT, stmt);

    SQLAllocHandle(SQL_HANDLE_STMT, db, &stmt);
    cout << "Sua lai thanh SELECT:\n";
    const char* correct = "SELECT Ssn,Lname,Salary,Dno FROM EMPLOYEE ORDER BY Ssn";
    if (SQL_SUCCEEDED(SQLExecDirectA(stmt, (SQLCHAR*)correct, SQL_NTS))) hienThi(stmt);
    else loi(SQL_HANDLE_STMT, stmt);
    SQLFreeHandle(SQL_HANDLE_STMT, stmt);
}

int main() {
    SetConsoleOutputCP(CP_UTF8);
    if (!ketNoi()) return 1;
    int chon;
    do {
        cout << "\n===== DEMO NHOM N25DCAT034 =====\n"
             << "1. Tim nhan vien\n2. Liet ke theo phong\n"
             << "3. Tang luong\n4. Goi stored procedure\n"
             << "5. SQL sai va sua\n0. Thoat\nChon: ";
        if (!(cin >> chon)) break;
        switch (chon) {
            case 1: timNhanVien(); break;
            case 2: lietKe(); break;
            case 3: tangLuong(); break;
            case 4: goiProcedure(); break;
            case 5: thuLoiSQL(); break;
            case 0: break;
            default: cout << "Chon tu 0 den 5.\n";
        }
    } while (chon != 0);
    SQLDisconnect(db);
    SQLFreeHandle(SQL_HANDLE_DBC, db);
    SQLFreeHandle(SQL_HANDLE_ENV, env);
    return 0;
}

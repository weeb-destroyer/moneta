import 'package:app/screens/ledger/import/models/models.dart';
import 'package:domain_shared/domain_shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CsvTransactionParser', () {
    test('parses 9-column Vietnamese CSV with UTF-8 BOM, signed VND amounts, and multiple contacts', () {
      const content =
          '\uFEFFngày,số tiền (âm/dương),nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú\r\n'
          '31/12/2026,"-150,000",Ăn trưa,Ăn uống,Cơm trưa,Sổ cá nhân,"An, Bình; An",Tiền mặt,Quán cơm\r\n'
          '2026-12-30,+15.000.000 đ,Lương tháng 12,Lương,,Sổ cá nhân,,Tài khoản ngân hàng,\r\n';

      final result = CsvTransactionParser.parse(content);

      expect(result.detectedDelimiter, ',');
      expect(result.totalDataRows, 2);
      expect(result.errors, isEmpty);
      expect(result.validRows, hasLength(2));

      final row1 = result.validRows[0];
      expect(row1.rowNumber, 2);
      expect(row1.date, DateTime(2026, 12, 31, 12));
      expect(row1.type, TransactionType.expense);
      expect(row1.amountMinor, 150000);
      expect(row1.description, 'Ăn trưa');
      expect(row1.categoryName, 'Ăn uống');
      expect(row1.subcategoryName, 'Cơm trưa');
      expect(row1.ledgerName, 'Sổ cá nhân');
      expect(row1.contactNames, ['An', 'Bình']);
      expect(row1.walletName, 'Tiền mặt');
      expect(row1.note, 'Quán cơm');

      final row2 = result.validRows[1];
      expect(row2.rowNumber, 3);
      expect(row2.date, DateTime(2026, 12, 30, 12));
      expect(row2.type, TransactionType.income);
      expect(row2.amountMinor, 15000000);
      expect(row2.subcategoryName, isNull);
      expect(row2.contactNames, isEmpty);
      expect(row2.note, isNull);

      expect(result.totalIncomeMinor, 15000000);
      expect(result.totalExpenseMinor, 150000);
    });

    test('auto-detects semicolon delimiter exported by Windows Excel', () {
      const content =
          'ngày;số tiền;nội dung;danh mục;danh mục con;sổ cái;người gắn kèm;ví;ghi chú\n'
          '05/12/2026;(50.000);Cà phê;Ăn uống;;Sổ cá nhân;;Tiền mặt;\n';

      final result = CsvTransactionParser.parse(content);

      expect(result.detectedDelimiter, ';');
      expect(result.errors, isEmpty);
      expect(result.validRows, hasLength(1));
      expect(result.validRows.first.type, TransactionType.expense);
      expect(result.validRows.first.amountMinor, 50000);
    });

    test('skips invalid rows with exact 1-based row numbers and reasons while keeping valid rows', () {
      final longDesc = 'a' * 201;
      final content =
          'ngày,số tiền,nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú\n'
          '31/02/2026,-50000,Ngày sai,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n'
          '10/12/2026,0,Bằng 0,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n'
          '10/12/2026,123.45,Số thập phân,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n'
          '10/12/2026,-10000,$longDesc,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n'
          '10/12/2026,-10000,Thiếu cha,,Cơm trưa,Sổ cá nhân,,Tiền mặt,\n'
          ',,,,,,,,\n'
          '10/12/2026,-25000.00,Hợp lệ,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n';

      final result = CsvTransactionParser.parse(content);

      expect(result.validRows, hasLength(1));
      expect(result.validRows.first.rowNumber, 8);
      expect(result.validRows.first.amountMinor, 25000);

      expect(result.errors, hasLength(5));
      expect(result.errors[0].rowNumber, 2);
      expect(result.errors[0].reason, CsvImportErrorReason.invalidDate);
      expect(result.errors[1].rowNumber, 3);
      expect(result.errors[1].reason, CsvImportErrorReason.zeroAmount);
      expect(result.errors[2].rowNumber, 4);
      expect(result.errors[2].reason, CsvImportErrorReason.invalidAmount);
      expect(result.errors[3].rowNumber, 5);
      expect(result.errors[3].reason, CsvImportErrorReason.descriptionTooLong);
      expect(result.errors[4].rowNumber, 6);
      expect(result.errors[4].reason, CsvImportErrorReason.subcategoryWithoutParent);
    });

    test('accepts Excel date variants: dd.MM.yyyy, dd/MM/yy, leading apostrophe, and US MM/dd/yyyy fallback', () {
      const content =
          'Ngày tháng,Thu/Chi,Nội dung,Danh mục,Danh mục con,Sổ cái,Người gắn kèm,Ví,Ghi chú\n'
          '31.12.2026,-10000,Chấm,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n'
          '31/12/26,-20000,Năm 2 số,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n'
          "'05/12/2026,-30000,Nháy đơn,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n"
          '12/31/2026,-40000,Excel US,Ăn uống,,Sổ cá nhân,,Tiền mặt,\n';

      final result = CsvTransactionParser.parse(content);

      expect(result.errors, isEmpty);
      expect(result.validRows, hasLength(4));
      expect(result.validRows[0].date, DateTime(2026, 12, 31, 12, 0, 0));
      expect(result.validRows[1].date, DateTime(2026, 12, 31, 12, 0, 1));
      expect(result.validRows[2].date, DateTime(2026, 12, 5, 12, 0, 0));
      expect(result.validRows[3].date, DateTime(2026, 12, 31, 12, 0, 2));
    });

    test('handles mixed delimiters when header uses commas and Excel data rows use semicolons', () {
      const content =
          'ngày,số tiền,nội dung,danh mục,danh mục con,sổ cái,người gắn kèm,ví,ghi chú\n'
          '26/02/2026;-30000;Mỳ xào;Sinh hoạt;Ăn ngoài;Cá nhân;;Tiền mặt;\n'
          '26/02/2026;58000;Lì xì;Nguồn thu phụ;Được tặng;Cá nhân;;Momo;Tết\n';

      final result = CsvTransactionParser.parse(content);

      expect(result.detectedDelimiter, ';');
      expect(result.errors, isEmpty);
      expect(result.validRows, hasLength(2));

      expect(result.validRows[0].date, DateTime(2026, 2, 26, 12));
      expect(result.validRows[0].type, TransactionType.expense);
      expect(result.validRows[0].amountMinor, 30000);
      expect(result.validRows[0].description, 'Mỳ xào');
      expect(result.validRows[0].categoryName, 'Sinh hoạt');
      expect(result.validRows[0].subcategoryName, 'Ăn ngoài');
      expect(result.validRows[0].ledgerName, 'Cá nhân');
      expect(result.validRows[0].walletName, 'Tiền mặt');

      expect(result.validRows[1].date, DateTime(2026, 2, 26, 12, 0, 1));
      expect(result.validRows[1].type, TransactionType.income);
      expect(result.validRows[1].amountMinor, 58000);
      expect(result.validRows[1].description, 'Lì xì');
      expect(result.validRows[1].categoryName, 'Nguồn thu phụ');
      expect(result.validRows[1].subcategoryName, 'Được tặng');
      expect(result.validRows[1].walletName, 'Momo');
      expect(result.validRows[1].note, 'Tết');
    });
  });
}

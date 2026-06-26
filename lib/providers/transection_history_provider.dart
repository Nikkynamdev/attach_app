import 'dart:convert';
import 'dart:math';

import 'package:attach/api/transection_api.dart';
import 'package:attach/modles/all_transection_model.dart';
import 'package:attach/providers/my_hleper.dart';
import 'package:attach/providers/profileProvider.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class TransectionHistoryProvider with ChangeNotifier {
  List<TransectionInfo> _transectionInfo = [];
  bool _loding = true;
  bool _lodingMore = false;
  int _page = 1;
  int _totalPage = 0;
  bool _hasMore = true;
  bool _error = false;
  String _errorMessage = '';

  List<TransectionInfo> get allTransection => _transectionInfo;
  bool get loading => _loding;
  bool get loadingMore => _lodingMore;
  bool get hasMore => _hasMore;
  bool get error => _error;
  String get errorMessage => _errorMessage;

  final TextEditingController _amountController = TextEditingController();
  TextEditingController get amountController => _amountController;

  clear() {
    _transectionInfo = [];
    _loding = true;
    _lodingMore = false;
    _page = 1;
    _hasMore = true;
    _error = false;
    _errorMessage = '';
    notifyListeners();
  }

  getAllTransection(BuildContext context, {bool isRefresh = false}) async {
    if (isRefresh) {
      _page = 1;
      _hasMore = true;
      _error = false;
      _transectionInfo = [];
    }

    // Don't load more if we're already loading or no more pages
    if (_lodingMore && !isRefresh) return;
    if (!_hasMore && !isRefresh) return;

    try {
      if (_page == 1) {
        _loding = true;
      } else {
        _lodingMore = true;
      }
      _error = false;
      notifyListeners();

      var resp = await TransectionApi().getAllTransection(_page);

      switch (resp.statusCode) {
        case 200:
          var d = jsonDecode(resp.body);
          AllTransectionResponceModel data = AllTransectionResponceModel.fromJson(d);

          _totalPage = data.page ?? 0;
          final newTransactions = data.data ?? [];

          if (_page == 1) {
            _transectionInfo = newTransactions;
          } else {
            _transectionInfo.addAll(newTransactions);
          }

          // Check if there are more pages to load
          _hasMore = newTransactions.isNotEmpty && _page < _totalPage;

          break;

        case 400:
          _error = true;
          _errorMessage = '${jsonDecode(resp.body)['message']}';
          MyHelper.snakeBar(
            context,
            title: 'Error',
            message: _errorMessage,
            type: SnakeBarType.error,
          );
          break;

        case 403:
          _error = true;
          _errorMessage = '${jsonDecode(resp.body)['message']}';
          MyHelper.snakeBar(
            context,
            title: 'Restricted Access',
            message: _errorMessage,
            type: SnakeBarType.error,
          );
          break;

        case 409:
          _error = true;
          _errorMessage = '${jsonDecode(resp.body)['message']}';
          MyHelper.snakeBar(
            context,
            title: 'Conflict',
            message: _errorMessage,
            type: SnakeBarType.error,
          );
          break;

        case 401:
          MyHelper.tokenExp(context);
          break;

        case 500:
          _error = true;
          _errorMessage = 'Server error';
          MyHelper.serverError(context, resp.body);
          break;

        default:
          _error = true;
          _errorMessage = '${resp.statusCode}\n${resp.body}';
          MyHelper.serverError(
            context,
            _errorMessage,
            title: 'Exception',
          );
          break;
      }
    } catch (e) {
      _error = true;
      _errorMessage = 'An error occurred: $e';
      MyHelper.snakeBar(
        context,
        title: 'Error',
        message: _errorMessage,
        type: SnakeBarType.error,
      );
    } finally {
      _loding = false;
      _lodingMore = false;
      notifyListeners();
    }
  }

  loadMore(BuildContext context) async {
    if (!_lodingMore && _hasMore) {
      _page++;
      await getAllTransection(context);
    }
  }

  refresh(BuildContext context) async {
    await getAllTransection(context, isRefresh: true);
  }

  withdrawMoney(BuildContext context, int amount, String bankId) async {
    var resp = await TransectionApi().createTransection(
      amount: amount,
      type: "DEBIT",
      bankId: bankId,
    );

    switch (resp.statusCode) {
      case 201:
        var d = jsonDecode(resp.body);
        refresh(context);
        await Provider.of<ProfileProvider>(
          context,
          listen: false,
        ).getUser(context);
        Navigator.pop(context);
        notifyListeners();
        break;

      case 400:
        MyHelper.snakeBar(
          context,
          title: 'Can Not Create Transaction',
          message: '${jsonDecode(resp.body)['message']}',
          type: SnakeBarType.error,
        );
        break;

      case 403:
        MyHelper.snakeBar(
          context,
          title: 'Restricted Server',
          message: '${jsonDecode(resp.body)['message']}',
          type: SnakeBarType.error,
        );
        break;

      case 409:
        MyHelper.snakeBar(
          context,
          title: 'Bank Cannot Add',
          message: '${jsonDecode(resp.body)['message']}',
          type: SnakeBarType.error,
        );
        break;

      case 401:
        MyHelper.tokenExp(context);
        break;

      case 500:
        MyHelper.serverError(context, resp.body);
        break;

      default:
        MyHelper.serverError(
          context,
          '${resp.statusCode}\n${resp.body}',
          title: 'Exception',
        );
        break;
    }
  }

  addMoneyInWallet(
      BuildContext context,
      int amount, {
        void Function()? onDone,
      }) async {
    if (amount < 100) {
      MyHelper.snakeBar(
        context,
        title: "Can't Add Money",
        message: "Add At Least 100 Rs.",
      );
      return;
    }

    var resp = await TransectionApi().createTransection(
      amount: amount,
      type: "CREDIT",
    );

    switch (resp.statusCode) {
      case 201:
        var d = jsonDecode(resp.body);
        await refresh(context);
        await Provider.of<ProfileProvider>(
          context,
          listen: false,
        ).getUser(context);
        notifyListeners();
        if (onDone != null) {
          onDone();
        }
        break;

      case 400:
        MyHelper.snakeBar(
          context,
          title: 'Can Not Create Transaction',
          message: '${jsonDecode(resp.body)['message']}',
          type: SnakeBarType.error,
        );
        break;

      case 403:
        MyHelper.snakeBar(
          context,
          title: 'Restricted Server',
          message: '${jsonDecode(resp.body)['message']}',
          type: SnakeBarType.error,
        );
        break;

      case 409:
        MyHelper.snakeBar(
          context,
          title: 'Bank Cannot Add',
          message: '${jsonDecode(resp.body)['message']}',
          type: SnakeBarType.error,
        );
        break;

      case 401:
        MyHelper.tokenExp(context);
        break;

      case 500:
        MyHelper.serverError(context, resp.body);
        break;

      default:
        MyHelper.serverError(
          context,
          '${resp.statusCode}\n${resp.body}',
          title: 'Exception',
        );
        break;
    }
  }
}
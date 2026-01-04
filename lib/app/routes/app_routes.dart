// Define routes constants
class Routes {
  Routes._();

  static const NAVIGATION = '/';
  static const HOME = '/home';
  static const LOGIN = '/login';
  static const ATTENDANCE = '/attendance';
  static const ATTENDANCE_CHECK_IN = '/attendance/check-in';
  static const ATTENDANCE_CHECK_OUT = '/attendance/check-out';
  static const PROFILE = '/profile';
  static const PROFILE_EDIT = '/profile/edit';
  static const PROFILE_CHANGE_PASSWORD = '/profile/change-password';
  static const SCHEDULE = '/schedule';
  static const ATTENDANCE_HISTORY = '/attendance-history';
  static const LEAVE_REQUEST = '/leave-request';
  static const LEAVE_REQUEST_HISTORY = '/leave-request/history';
  static const LEAVE_REQUEST_STATUS = '/leave-request/status';

  static const INITIAL = NAVIGATION;
}

abstract class AppPaths {
  AppPaths._();

  static const HOME = '/home';
  static const LOGIN = '/login';
  static const PROFILE = '/profile';
  static const SCHEDULE = '/schedule';
  static const ATTENDANCE = '/attendance';
  static const ATTENDANCE_CHECK_IN = '/attendance/check-in';
  static const ATTENDANCE_CHECK_OUT = '/attendance/check-out';
  static const PROFILE_EDIT = '/profile/edit';
  static const PROFILE_CHANGE_PASSWORD = '/profile/change-password';
  static const ATTENDANCE_HISTORY = '/attendance/history';
  static const LEAVE_REQUEST = '/leave-request';
  static const LEAVE_REQUEST_HISTORY = '/leave-request/history';
  static const LEAVE_REQUEST_STATUS = '/leave-request/status';
}

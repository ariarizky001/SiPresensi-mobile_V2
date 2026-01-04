import 'package:get/get.dart';
import 'app_routes.dart';
import '../modules/login/views/login_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/attendance/views/attendance_check_view.dart';
import '../modules/attendance/bindings/attendance_binding.dart';
import '../modules/schedule/bindings/schedule_binding.dart';
import '../modules/schedule/views/schedule_view.dart';
import '../modules/attendance_history/bindings/attendance_history_binding.dart';
import '../modules/attendance_history/views/attendance_history_view.dart';
import '../modules/navigation/bindings/navigation_binding.dart';
import '../modules/navigation/views/navigation_view.dart';
import '../modules/leave_request/bindings/leave_request_binding.dart';
import '../modules/leave_request/views/leave_request_view.dart';
import '../modules/leave_request/views/leave_request_history_view.dart';
import '../modules/leave_request/views/current_leave_status_view.dart';

class AppPages {
  AppPages._();

  static final String INITIAL = Routes.LOGIN;

  static final List<GetPage> routes = [
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.NAVIGATION,
      page: () => const NavigationView(),
      binding: NavigationBinding(),
    ),
    GetPage(
      name: Routes.ATTENDANCE_CHECK_IN,
      page: () => const AttendanceCheckView(isCheckIn: true),
      binding: AttendanceBinding(),
    ),
    GetPage(
      name: Routes.ATTENDANCE_CHECK_OUT,
      page: () => const AttendanceCheckView(isCheckIn: false),
      binding: AttendanceBinding(),
    ),
    GetPage(
      name: Routes.SCHEDULE,
      page: () => const ScheduleView(),
      binding: ScheduleBinding(),
    ),
    GetPage(
      name: Routes.ATTENDANCE_HISTORY,
      page: () => const AttendanceHistoryView(),
      binding: AttendanceHistoryBinding(),
    ),
    GetPage(
      name: Routes.LEAVE_REQUEST,
      page: () => const LeaveRequestView(),
      binding: LeaveRequestBinding(),
    ),
    GetPage(
      name: Routes.LEAVE_REQUEST_HISTORY,
      page: () => const LeaveRequestHistoryView(),
      binding: LeaveRequestBinding(),
    ),
    GetPage(
      name: Routes.LEAVE_REQUEST_STATUS,
      page: () => const CurrentLeaveStatusView(),
      binding: LeaveRequestBinding(),
    ),
  ];
}

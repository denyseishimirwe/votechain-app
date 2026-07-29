// ignore: unused_import — needed once the temporary bypass is removed
// import 'package:cloud_firestore/cloud_firestore.dart';
// ignore: unused_import — needed once the temporary bypass is removed
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'admin_access_state.dart';

class AdminAccessCubit extends Cubit<AdminAccessState> {
  AdminAccessCubit() : super(AdminAccessLoading()) {
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    // TODO: remove once Auth is merged — see PROJECT_CONTEXT.md
    // Grants admin access unconditionally so the Admin module can be tested
    // before Divine's login flow exists. Once Auth is merged:
    //   1. Uncomment the block below.
    //   2. Remove the two lines after this comment.
    //   3. Restore the two commented-out imports at the top of this file.
    emit(AdminAccessGranted());
    return;

    // ignore: dead_code — real role-check logic, restore after auth merge
    // final user = FirebaseAuth.instance.currentUser;
    // if (user == null) { emit(AdminAccessDenied()); return; }
    // final doc = await FirebaseFirestore.instance
    //     .collection('Users').doc(user.uid).get();
    // final role = doc.data()?['role'];
    // if (role == 'admin') { emit(AdminAccessGranted()); }
    // else { emit(AdminAccessDenied()); }
  }
}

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
    // TEMPORARY BYPASS — grants admin access unconditionally for testing.
    // TODO: remove these two lines once Divine's Auth module is merged and a
    // real logged-in admin user exists, then uncomment the block below.
    emit(AdminAccessGranted());
    return;

    // ignore: dead_code — kept so real logic is ready to restore after auth merge
    // final user = FirebaseAuth.instance.currentUser;
    // if (user == null) { emit(AdminAccessDenied()); return; }
    // final doc = await FirebaseFirestore.instance
    //     .collection('Users').doc(user.uid).get();
    // final role = doc.data()?['role'];
    // if (role == 'admin') { emit(AdminAccessGranted()); }
    // else { emit(AdminAccessDenied()); }
  }
}
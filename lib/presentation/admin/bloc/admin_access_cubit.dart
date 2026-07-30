import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'admin_access_state.dart';

class AdminAccessCubit extends Cubit<AdminAccessState> {
  AdminAccessCubit() : super(AdminAccessLoading()) {
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      emit(AdminAccessDenied());
      return;
    }

    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(user.uid)
        .get();

    final role = doc.data()?['role'];

    if (role == 'admin') {
      emit(AdminAccessGranted());
    } else {
      emit(AdminAccessDenied());
    }
  }
}

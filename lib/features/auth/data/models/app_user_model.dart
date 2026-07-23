import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/core/entities/app_user.dart';

part 'app_user_model.freezed.dart';
part 'app_user_model.g.dart';

@freezed
abstract class AppUserModel with _$AppUserModel {
  const factory AppUserModel({
    required String id,
    String? email,
    String? displayName,
  }) = _AppUserModel;

  factory AppUserModel.fromFirebaseUser(firebase.User user) => AppUserModel(
    id: user.uid,
    email: user.email,
    displayName: user.displayName,
  );

  factory AppUserModel.fromEntity(AppUser user) => AppUserModel(
    id: user.id,
    email: user.email,
    displayName: user.displayName,
  );

  factory AppUserModel.fromJson(Map<String, dynamic> json) =>
      _$AppUserModelFromJson(json);

  const AppUserModel._();

  AppUser toEntity() => AppUser(id: id, email: email, displayName: displayName);
}

import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class ManageUserState extends Equatable with FormzMixin {
  const ManageUserState({
    required this.isEdit,
    this.firstNameInput = const UserFirstNameInput.pure(),
    this.lastNameInput = const UserLastNameInput.pure(),
    this.usernameInput = const UsernameInput.pure(),
    this.emailAddressInput = const EmailAddressInput.pure(),
    this.phoneNumberInput = const PhoneNumberInput.pure(),
    this.passwordInput = const PasswordInput.pure(),
    this.avatarFile = const Optional.empty(),
    this.avatar = const Optional.empty(),
    this.isActive = true,
    this.isSuperuser = false,
    this.isStaff = false,
    this.status = const ProgressStatus.initial(),
  });

  final bool isEdit;
  final UserFirstNameInput firstNameInput;
  final UserLastNameInput lastNameInput;
  final UsernameInput usernameInput;
  final EmailAddressInput emailAddressInput;
  final PhoneNumberInput phoneNumberInput;
  final PasswordInput passwordInput;
  final Optional<XFile> avatarFile;
  final Optional<FileAttachment> avatar;
  final bool isActive;
  final bool isSuperuser;
  final bool isStaff;
  final ProgressStatus<UserData> status;

  @override
  List<Object?> get props => [
    isEdit,
    firstNameInput,
    lastNameInput,
    usernameInput,
    emailAddressInput,
    phoneNumberInput,
    passwordInput,
    avatarFile,
    avatar,
    isActive,
    isSuperuser,
    isStaff,
    status,
  ];

  @override
  List<FormzInput<Object, Object?>> get inputs => [
    firstNameInput,
    lastNameInput,
    usernameInput,
    emailAddressInput,
    phoneNumberInput,
    if (!isEdit) passwordInput,
  ];

  ManageUserState copyWith({
    UserFirstNameInput? firstNameInput,
    UserLastNameInput? lastNameInput,
    UsernameInput? usernameInput,
    EmailAddressInput? emailAddressInput,
    PhoneNumberInput? phoneNumberInput,
    PasswordInput? passwordInput,
    Optional<XFile>? avatarFile,
    Optional<FileAttachment>? avatar,
    bool? isActive,
    bool? isSuperuser,
    bool? isStaff,
    ProgressStatus<UserData>? status,
  }) {
    return ManageUserState(
      isEdit: isEdit,
      firstNameInput: firstNameInput ?? this.firstNameInput,
      lastNameInput: lastNameInput ?? this.lastNameInput,
      usernameInput: usernameInput ?? this.usernameInput,
      emailAddressInput: emailAddressInput ?? this.emailAddressInput,
      phoneNumberInput: phoneNumberInput ?? this.phoneNumberInput,
      passwordInput: passwordInput ?? this.passwordInput,
      avatarFile: avatarFile ?? this.avatarFile,
      avatar: avatar ?? this.avatar,
      isActive: isActive ?? this.isActive,
      isSuperuser: isSuperuser ?? this.isSuperuser,
      isStaff: isStaff ?? this.isStaff,
      status: status ?? this.status,
    );
  }
}

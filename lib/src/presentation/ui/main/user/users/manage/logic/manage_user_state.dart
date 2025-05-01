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
    this.groups = const [],
    this.isActive = true,
    this.isSuperuser = false,
    this.isStaff = false,
    this.status = const ProgressStatus.initial(),
    this.formData = const DataState(),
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
  final List<GroupData> groups;
  final bool isActive;
  final bool isSuperuser;
  final bool isStaff;
  final ProgressStatus<UserData> status;
  final DataState<UsersFormData> formData;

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
    groups,
    isActive,
    isSuperuser,
    isStaff,
    status,
    formData,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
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
    List<GroupData>? groups,
    bool? isActive,
    bool? isSuperuser,
    bool? isStaff,
    ProgressStatus<UserData>? status,
    DataState<UsersFormData>? formData,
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
      groups: groups ?? this.groups,
      isActive: isActive ?? this.isActive,
      isSuperuser: isSuperuser ?? this.isSuperuser,
      isStaff: isStaff ?? this.isStaff,
      status: status ?? this.status,
      formData: formData ?? this.formData,
    );
  }
}

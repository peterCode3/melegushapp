import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class EditProfileState extends Equatable with FormzMixin {
  const EditProfileState({
    this.firstNameInput = const UserFirstNameInput.pure(),
    this.lastNameInput = const UserLastNameInput.pure(),
    this.usernameInput = const UsernameInput.pure(),
    this.emailAddressInput = const EmailAddressInput.pure(),
    this.phoneNumberInput = const PhoneNumberInput.pure(),
    this.avatarFile = const Optional.empty(),
    this.avatar = const Optional.empty(),
    this.status = const ProgressStatus.initial(),
  });

  final UserFirstNameInput firstNameInput;
  final UserLastNameInput lastNameInput;
  final UsernameInput usernameInput;
  final EmailAddressInput emailAddressInput;
  final PhoneNumberInput phoneNumberInput;
  final Optional<XFile> avatarFile;
  final Optional<FileAttachment> avatar;
  final ProgressStatus<UserProfileData> status;

  @override
  List<Object?> get props => [
    firstNameInput,
    lastNameInput,
    usernameInput,
    emailAddressInput,
    phoneNumberInput,
    avatarFile,
    avatar,
    status,
  ];

  @override
  List<FormzInput<Object, Object?>> get inputs => [
    firstNameInput,
    lastNameInput,
    usernameInput,
    emailAddressInput,
    phoneNumberInput,
  ];

  EditProfileState copyWith({
    UserFirstNameInput? firstNameInput,
    UserLastNameInput? lastNameInput,
    UsernameInput? usernameInput,
    EmailAddressInput? emailAddressInput,
    PhoneNumberInput? phoneNumberInput,
    Optional<XFile>? avatarFile,
    Optional<FileAttachment>? avatar,
    ProgressStatus<UserProfileData>? status,
  }) {
    return EditProfileState(
      firstNameInput: firstNameInput ?? this.firstNameInput,
      lastNameInput: lastNameInput ?? this.lastNameInput,
      usernameInput: usernameInput ?? this.usernameInput,
      emailAddressInput: emailAddressInput ?? this.emailAddressInput,
      phoneNumberInput: phoneNumberInput ?? this.phoneNumberInput,
      avatarFile: avatarFile ?? this.avatarFile,
      avatar: avatar ?? this.avatar,
      status: status ?? this.status,
    );
  }
}

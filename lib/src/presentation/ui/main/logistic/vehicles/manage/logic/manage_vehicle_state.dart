import 'package:cross_file/cross_file.dart';
import 'package:equatable/equatable.dart';
import 'package:formz/formz.dart';
import 'package:melegush/src/core/core.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/utils/utils.dart';

class ManageLogisticVehicleState extends Equatable with FormzMixin {
  const ManageLogisticVehicleState({
    required this.isEdit,
    this.formData = const DataState(),
    this.status = const ProgressStatus.initial(),
    this.documents = const [],
    this.photos = const [],
    this.deliveryHistory = const [],
    this.characteristicsForm = const VehicleCharacteristicsForm(),
    this.titleForm = const VehicleTitleForm(),
    this.manufacturerInput = const VehicleManufacturerInput.pure(),
    this.modelInput = const VehicleModelInput.pure(),
    this.vinInput = const VehicleVinInput.pure(),
    this.customerInput = const VehicleCustomerInput.pure(),
    this.destinationInput = const VehicleDestinationInput.pure(),
    this.containerNumberInput = const VehicleContainerNumberInput.pure(),
    this.keys = false,
    this.hybrid = false,
  });

  final bool isEdit;
  final DataState<LogisticVehicleFormData> formData;
  final ProgressStatus<PartialLogisticVehicleData> status;
  final List<DocumentForm> documents;
  final List<VehiclePhotoForm> photos;
  final List<DeliveryHistoryForm> deliveryHistory;
  final VehicleCharacteristicsForm characteristicsForm;
  final VehicleTitleForm titleForm;
  final VehicleManufacturerInput manufacturerInput;
  final VehicleModelInput modelInput;
  final VehicleVinInput vinInput;
  final VehicleCustomerInput customerInput;
  final VehicleDestinationInput destinationInput;
  final VehicleContainerNumberInput containerNumberInput;
  final bool keys;
  final bool hybrid;

  @override
  List<Object?> get props => [
    isEdit,
    formData,
    status,
    documents,
    photos,
    deliveryHistory,
    characteristicsForm,
    titleForm,
    manufacturerInput,
    modelInput,
    vinInput,
    customerInput,
    destinationInput,
    containerNumberInput,
    keys,
    hybrid,
  ];

  @override
  List<FormzInput<Object?, Object?>> get inputs => [
    manufacturerInput,
    modelInput,
    vinInput,
    customerInput,
    destinationInput,
    containerNumberInput,
  ];

  @override
  bool get isValid =>
      super.isValid &&
      titleForm.isValid &&
      characteristicsForm.isValid &&
      documents.every((element) => element.isValid) &&
      deliveryHistory.every((element) => element.isValid);

  @override
  bool get isPure =>
      super.isPure &&
      titleForm.isPure &&
      characteristicsForm.isPure &&
      documents.every((element) => element.isPure) &&
      deliveryHistory.every((element) => element.isPure);

  ManageLogisticVehicleState copyWith({
    ProgressStatus<PartialLogisticVehicleData>? status,
    DataState<LogisticVehicleFormData>? formData,
    List<DocumentForm>? documents,
    List<VehiclePhotoForm>? photos,
    List<DeliveryHistoryForm>? deliveryHistory,
    VehicleCharacteristicsForm? characteristicsForm,
    VehicleTitleForm? titleForm,
    VehicleManufacturerInput? manufacturerInput,
    VehicleModelInput? modelInput,
    VehicleVinInput? vinInput,
    VehicleCustomerInput? customerInput,
    VehicleDestinationInput? destinationInput,
    VehicleContainerNumberInput? containerNumberInput,
    bool? keys,
    bool? hybrid,
  }) {
    return ManageLogisticVehicleState(
      isEdit: isEdit,
      formData: formData ?? this.formData,
      status: status ?? this.status,
      documents: documents ?? this.documents,
      photos: photos ?? this.photos,
      deliveryHistory: deliveryHistory ?? this.deliveryHistory,
      characteristicsForm: characteristicsForm ?? this.characteristicsForm,
      titleForm: titleForm ?? this.titleForm,
      manufacturerInput: manufacturerInput ?? this.manufacturerInput,
      modelInput: modelInput ?? this.modelInput,
      vinInput: vinInput ?? this.vinInput,
      customerInput: customerInput ?? this.customerInput,
      destinationInput: destinationInput ?? this.destinationInput,
      containerNumberInput: containerNumberInput ?? this.containerNumberInput,
      keys: keys ?? this.keys,
      hybrid: hybrid ?? this.hybrid,
    );
  }
}

enum VehicleManufacturerInputError { required }

class VehicleManufacturerInput extends FormzInput<String, VehicleManufacturerInputError> {
  const VehicleManufacturerInput.pure() : super.pure('');

  const VehicleManufacturerInput.dirty(super.value) : super.dirty();

  @override
  VehicleManufacturerInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleManufacturerInputError.required;
    return null;
  }
}

enum VehicleModelInputError { required }

class VehicleModelInput extends FormzInput<String, VehicleModelInputError> {
  const VehicleModelInput.pure() : super.pure('');

  const VehicleModelInput.dirty(super.value) : super.dirty();

  @override
  VehicleModelInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleModelInputError.required;
    return null;
  }
}

enum VehicleVinInputError { required }

class VehicleVinInput extends FormzInput<String, VehicleVinInputError> {
  const VehicleVinInput.pure() : super.pure('');

  const VehicleVinInput.dirty(super.value) : super.dirty();

  @override
  VehicleVinInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleVinInputError.required;
    return null;
  }
}

enum VehicleCustomerInputError { required }

class VehicleCustomerInput extends FormzInput<int?, VehicleCustomerInputError> {
  const VehicleCustomerInput.pure() : super.pure(null);

  const VehicleCustomerInput.dirty(super.value) : super.dirty();

  @override
  VehicleCustomerInputError? validator(int? value) {
    if (value == null) return VehicleCustomerInputError.required;
    return null;
  }
}

class VehicleDestinationInput extends FormzInput<int?, Null> {
  const VehicleDestinationInput.pure() : super.pure(null);

  const VehicleDestinationInput.dirty(super.value) : super.dirty();

  @override
  Null validator(int? value) {
    return null;
  }
}

enum VehicleContainerNumberInputError { required }

class VehicleContainerNumberInput extends FormzInput<String, VehicleContainerNumberInputError> {
  const VehicleContainerNumberInput.pure() : super.pure('');

  const VehicleContainerNumberInput.dirty(super.value) : super.dirty();

  @override
  VehicleContainerNumberInputError? validator(String value) {
    if (value.trim().isEmpty) return VehicleContainerNumberInputError.required;
    return null;
  }
}

class VehiclePhotoForm extends Equatable {
  const VehiclePhotoForm({this.id, required this.categoryId, this.attachmentFile, this.attachment});

  final int? id;
  final int categoryId;
  final XFile? attachmentFile;
  final FileAttachment? attachment;

  @override
  List<Object?> get props => [id, categoryId, attachmentFile, attachment];
}

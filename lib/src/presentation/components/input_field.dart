import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

class InputFieldLabel extends StatelessWidget {
  const InputFieldLabel(this.data, {super.key});

  final String data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(data, style: theme.textTheme.bodyMedium);
  }
}

class InputFieldDecoration extends StatelessWidget {
  const InputFieldDecoration({super.key, required this.labelText, required this.child});

  final String labelText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: Spacing.xSmall,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [InputFieldLabel(labelText), child],
    );
  }
}

class PasswordTextField extends StatefulWidget {
  const PasswordTextField({
    super.key,
    required this.controller,
    this.focusNode,
    this.autofocus = false,
    this.validator,
    this.autofillHints,
    this.textInputAction,
    required this.hintText,
    required this.labelText,
    this.errorText,
    this.onChanged,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final FormFieldValidator<String>? validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final String hintText;
  final String labelText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return InputFieldDecoration(
      labelText: widget.labelText,
      child: TextFormField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        obscureText: !_isPasswordVisible,
        obscuringCharacter: '●',
        autovalidateMode: AutovalidateMode.onUserInteraction,
        autofillHints: widget.autofillHints,
        validator: widget.validator,
        onTapOutside: (event) => FocusScope.of(context).unfocus(),
        textInputAction: widget.textInputAction,
        keyboardType: TextInputType.emailAddress,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onFieldSubmitted,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9!@#$%^&*_,.?’:;"]')),
          LengthLimitingTextInputFormatter(56),
        ],
        decoration: InputDecoration(
          hintText: widget.hintText,
          errorText: widget.errorText,
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _isPasswordVisible = !_isPasswordVisible;
              });
            },
            icon: SvgIcon(_isPasswordVisible ? SvgIcons.eye : SvgIcons.eyeSlash),
          ),
        ),
      ),
    );
  }
}

class SearchInputField extends StatelessWidget {
  const SearchInputField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    this.onChanged,
    this.onTyping,
    required this.onSearch,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<bool>? onTyping;
  final ValueSetter<String> onSearch;
  final VoidCallback onClear;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      onChanged: (value) {
        onTyping?.call(true);
        onChanged?.call(value);
      },
      onFieldSubmitted: (value) {
        onTyping?.call(false);
        onSearch.call(value);
      },
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      style: const TextStyle(fontSize: 14),
      enableSuggestions: true,
      decoration: InputDecoration(
        filled: true,
        hintText: hintText,
        prefixIcon: IconButton(
          onPressed: () {
            onTyping?.call(false);
            onSearch.call(controller.text);
          },
          visualDensity: VisualDensity.compact,
          icon: const SvgIcon(SvgIcons.search),
        ),
        suffixIcon: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, child) {
            return Visibility(visible: value.text.isNotEmpty, child: child!);
          },
          child: IconButton(
            onPressed: onClear,
            visualDensity: VisualDensity.compact,
            icon: const SvgIcon(SvgIcons.close, size: 20),
          ),
        ),
      ),
    );
  }
}

class FileInputField extends StatelessWidget {
  const FileInputField({
    super.key,
    this.attachment,
    this.file,
    required this.onSelectFile,
    required this.onRemoveFile,
    this.label,
  });

  final String? label;
  final FileAttachment? attachment;
  final XFile? file;
  final VoidCallback onSelectFile;
  final VoidCallback onRemoveFile;

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    Widget? child;
    if (file != null) {
      child = Text(file!.name, style: context.theme.textTheme.bodyLarge);
    } else if (attachment != null) {
      child = Text(attachment!.name, style: context.theme.textTheme.bodyLarge);
    }

    return GestureDetector(
      onTap: onSelectFile,
      child: InputDecorator(
        isEmpty: attachment == null && file == null,
        decoration: InputDecoration(
          hintText: localizations.fileInputFieldHint,
          labelText: label ?? localizations.fileInputFieldLabel,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          suffixIcon: IconButton(
            onPressed: () {
              if (attachment != null || file != null) {
                onRemoveFile();
              } else {
                onSelectFile();
              }
            },
            icon: SvgIcon(attachment == null && file == null ? SvgIcons.upload : SvgIcons.close),
          ),
        ),
        child: child,
      ),
    );
  }
}

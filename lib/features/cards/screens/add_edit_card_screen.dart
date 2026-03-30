import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/vault_text_field.dart';
import '../../../data/models/vault_item.dart';
import '../providers/cards_provider.dart';

class AddEditCardScreen extends StatefulWidget {
  final VaultItem? item;
  const AddEditCardScreen({super.key, this.item});

  @override
  State<AddEditCardScreen> createState() => _AddEditCardScreenState();
}

class _AddEditCardScreenState extends State<AddEditCardScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _numberCtrl;
  late final TextEditingController _holderCtrl;
  late final TextEditingController _expiryCtrl;
  late final TextEditingController _cvvCtrl;
  late final TextEditingController _notesCtrl;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.item?.title ?? '');
    _numberCtrl = TextEditingController(text: widget.item?.cardNumber ?? '');
    _holderCtrl = TextEditingController(text: widget.item?.holderName ?? '');
    _expiryCtrl = TextEditingController(text: widget.item?.expiryDate ?? '');
    _cvvCtrl = TextEditingController(text: widget.item?.cvv ?? '');
    _notesCtrl = TextEditingController(text: widget.item?.notes ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _numberCtrl.dispose();
    _holderCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CardsProvider>();
    if (_isEditing) {
      await provider.update(
        widget.item!,
        title: _titleCtrl.text.trim(),
        cardNumber: _numberCtrl.text.trim(),
        holderName: _holderCtrl.text.trim(),
        expiryDate: _expiryCtrl.text.trim(),
        cvv: _cvvCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
    } else {
      await provider.add(
        title: _titleCtrl.text.trim(),
        cardNumber: _numberCtrl.text.trim(),
        holderName: _holderCtrl.text.trim(),
        expiryDate: _expiryCtrl.text.trim(),
        cvv: _cvvCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Card' : 'Add Card'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text(
              'Save',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              VaultTextField(
                controller: _titleCtrl,
                label: 'Card Name',
                hint: 'e.g. Visa Gold',
                prefixIcon: Icons.credit_card_rounded,
                autofocus: !_isEditing,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              VaultTextField(
                controller: _numberCtrl,
                label: 'Card Number',
                hint: '1234 5678 9012 3456',
                prefixIcon: Icons.numbers_rounded,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(16),
                  _CardNumberFormatter(),
                ],
                validator: (v) {
                  if (v == null || v.replaceAll(' ', '').length < 13) {
                    return 'Enter a valid card number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              VaultTextField(
                controller: _holderCtrl,
                label: 'Card Holder Name',
                hint: 'John Doe',
                prefixIcon: Icons.person_outline_rounded,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: VaultTextField(
                      controller: _expiryCtrl,
                      label: 'Expiry',
                      hint: 'MM/YY',
                      prefixIcon: Icons.calendar_today_rounded,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                        _ExpiryDateFormatter(),
                      ],
                      validator: (v) {
                        if (v == null || v.length < 5) return 'MM/YY';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: VaultTextField(
                      controller: _cvvCtrl,
                      label: 'CVV',
                      hint: '123',
                      prefixIcon: Icons.lock_outline_rounded,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      validator: (v) {
                        if (v == null || v.length < 3) return 'Invalid';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              VaultTextField(
                controller: _notesCtrl,
                label: 'Notes (optional)',
                hint: 'Any additional details...',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(text[i]);
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll('/', '');
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(text[i]);
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../themes/app_theme.dart';
import '../services/currency_service.dart';
import '../models/currency.dart';
import '../widgets/glass_card.dart';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  Currency? _from;
  Currency? _to;
  final _amountController = TextEditingController(text: '1');
  double _result = 0;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final service = context.read<CurrencyService>();
      if (service.currencies.length >= 2) {
        setState(() {
          _from = service.currencies.firstWhere((c) => c.code == 'USD');
          _to = service.currencies.firstWhere((c) => c.code == 'PHP');
        });
        _calculate();
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (_from != null && _to != null) {
      final amount = double.tryParse(_amountController.text) ?? 0;
      final service = context.read<CurrencyService>();
      setState(() {
        _result = service.convert(amount, _from!, _to!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currencyService = context.watch<CurrencyService>();

    if (_from == null || _to == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Currency Converter')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Currency Converter'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: isDark ? AppColors.textDark : AppColors.textPrimary),
            onPressed: () => currencyService.refresh(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GlassCard(
              glowColor: AppColors.accentPink,
              child: Column(
                children: [
                  // From currency
                  _buildCurrencyRow(
                    context,
                    isDark,
                    _from!,
                    true,
                  ),
                  const SizedBox(height: 8),
                  // Amount input
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                      fontSize: 36,
                      fontWeight: FontWeight.w200,
                    ),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Enter amount',
                      hintStyle: TextStyle(
                        color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    onChanged: (_) => _calculate(),
                  ),
                  const SizedBox(height: 16),
                  // Swap button
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          final temp = _from;
                          _from = _to;
                          _to = temp;
                        });
                        _calculate();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.accentPink.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.accentPink.withValues(alpha: 0.2)),
                        ),
                        child: const Icon(Icons.swap_vert, color: AppColors.accentPink, size: 28),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // To currency
                  _buildCurrencyRow(
                    context,
                    isDark,
                    _to!,
                    false,
                  ),
                  const SizedBox(height: 8),
                  // Result
                  Text(
                    _result.toStringAsFixed(2),
                    style: const TextStyle(
                      color: AppColors.accentPink,
                      fontSize: 42,
                      fontWeight: FontWeight.w200,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (currencyService.lastUpdate != null)
              Text(
                'Updated: ${currencyService.lastUpdate}',
                style: TextStyle(
                  color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Popular Rates',
                  style: TextStyle(
                    color: isDark ? AppColors.textDark : AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (currencyService.loading)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.accentPink,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ...currencyService.currencies
                .where((c) => c.code != _from!.code)
                .take(8)
                .map((c) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Text(c.flag, style: const TextStyle(fontSize: 22)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${c.code} - ${c.name}',
                                    style: TextStyle(
                                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              (currencyService.convert(1, _from!, c)).toStringAsFixed(4),
                              style: TextStyle(
                                color: AppColors.accentPink,
                                fontWeight: FontWeight.w500,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrencyRow(BuildContext context, bool isDark, Currency currency, bool isFrom) {
    return GestureDetector(
      onTap: () => _showCurrencyPicker(context, isDark, currency, isFrom),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: (isDark ? AppColors.darkCard2 : AppColors.lightBg).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Text(currency.flag, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currency.code,
                    style: TextStyle(
                      color: isDark ? AppColors.textDark : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    currency.name,
                    style: TextStyle(
                      color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_drop_down, color: isDark ? AppColors.textDarkSecondary : AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, bool isDark, Currency current, bool isFrom) {
    final service = context.read<CurrencyService>();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _CurrencyPickerSheet(
        currencies: service.currencies,
        isDark: isDark,
        onSelect: (currency) {
          setState(() {
            if (isFrom) {
              _from = currency;
            } else {
              _to = currency;
            }
          });
          _calculate();
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _CurrencyPickerSheet extends StatefulWidget {
  final List<Currency> currencies;
  final bool isDark;
  final Function(Currency) onSelect;

  const _CurrencyPickerSheet({
    required this.currencies,
    required this.isDark,
    required this.onSelect,
  });

  @override
  State<_CurrencyPickerSheet> createState() => _CurrencyPickerSheetState();
}

class _CurrencyPickerSheetState extends State<_CurrencyPickerSheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.currencies.where((c) =>
        c.code.toLowerCase().contains(_search.toLowerCase()) ||
        c.name.toLowerCase().contains(_search.toLowerCase())).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkBorder : AppColors.lightBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search currency...',
                hintStyle: TextStyle(
                  color: widget.isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                ),
                prefixIcon: Icon(Icons.search, color: widget.isDark ? AppColors.textDarkSecondary : AppColors.textSecondary),
                filled: true,
                fillColor: widget.isDark ? AppColors.darkCard2 : AppColors.lightBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              style: TextStyle(
                color: widget.isDark ? AppColors.textDark : AppColors.textPrimary,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filtered.length,
              separatorBuilder: (_, _) => Divider(
                color: widget.isDark ? AppColors.darkBorder : AppColors.lightBorder,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final currency = filtered[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  leading: Text(currency.flag, style: const TextStyle(fontSize: 28)),
                  title: Text(
                    '${currency.code} - ${currency.name}',
                    style: TextStyle(
                      color: widget.isDark ? AppColors.textDark : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                  trailing: Text(
                    currency.rate.toStringAsFixed(4),
                    style: TextStyle(
                      color: widget.isDark ? AppColors.textDarkSecondary : AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  onTap: () => widget.onSelect(currency),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

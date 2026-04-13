import 'package:chattik/global_widgets/form_field/custom_form_field.dart';
import 'package:chattik/l10n/app_localizations.dart';
import 'package:chattik/screens/payments/subscription/provider/selected_subscription_notifier.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EnterNumber extends ConsumerWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final List<String>? allowedCountries;
  final Function(CountryCode)? onChanged;
  const EnterNumber(
      {super.key,
      required this.controller,
      this.validator,
      this.onChanged,
      this.allowedCountries});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final subscription = ref.watch(selectedSubscriptionNotifier);
    return Column(
      children: [
        if (subscription != null) ...[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: colorScheme.outline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.selectedPlan,
                      style: textTheme.bodySmall?.copyWith(fontSize: 16.sp),
                    ),
                    Text(
                      "${subscription.planName} ${subscription.formattedPriceLabel}",
                      style: textTheme.bodyMedium?.copyWith(
                          fontSize: 20.sp, color: colorScheme.primary),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    AppLocalizations.of(context)!.changePlan,
                    style: textTheme.bodyMedium
                        ?.copyWith(fontSize: 14.sp, color: colorScheme.primary),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 25.h,
          ),
        ],
        CustomFormField(
            keyboardType: TextInputType.phone,
            controller: controller,
            validator: validator,
            prefixIcon: CountryCodePicker(
              dialogSize: Size(350.w, 500.h),
              countryFilter: allowedCountries ?? [],
              dialogBackgroundColor: colorScheme.surface,
              dialogTextStyle: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
              searchDecoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.searchCountry,
                hintStyle: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: colorScheme.outline),
                ),
                prefixIconColor: colorScheme.primary,
              ),
              padding: EdgeInsets.zero,
              onChanged: onChanged,
              textStyle: textTheme.bodySmall?.copyWith(fontSize: 16),
              showFlag: true,
              hideCloseIcon: true,
              hideSearch: false,
              initialSelection: 'PK',
              showCountryOnly: false,
              showOnlyCountryWhenClosed: false,
              alignLeft: false,
            ),
            hintText: AppLocalizations.of(context)!.phoneNumber),
      ],
    );
  }
}

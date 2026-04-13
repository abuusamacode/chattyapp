import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class WithdrawSelectionTile extends StatelessWidget {
  final String logo;
  final bool isSelected;
  final String accountNumber;
  final Function()? onTap;
  const WithdrawSelectionTile(
      {super.key, required this.logo, required this.accountNumber, this.isSelected = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
            vertical: 20.h,
            horizontal: 20.w),
        decoration: BoxDecoration(
          color: colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset(logo,width: 22.w,height: 22.h,),
                SizedBox(width: 15.w),
                Text(accountNumber,style:textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                ) ),
              ],
            ),
            Icon(Icons.check_circle,
              color: isSelected ? colorScheme.primary : Color(0xFFD9D9D9),
              size: 25.sp,
            ),
          ],
        ),
      ),
    );
  }
}

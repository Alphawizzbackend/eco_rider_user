import 'package:eco_rider_user/Helper/Colors.dart';
import 'package:eco_rider_user/Helper/responsive.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SimBtn extends StatelessWidget {
  final String? title;
  final VoidCallback? onBtnSelected;
  double? size;

  SimBtn({Key? key, this.title, this.onBtnSelected, this.size})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _buildBtnAnimation(context);
  }

  Widget _buildBtnAnimation(BuildContext context) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      child: Container(
          width: double.infinity,
          height: Responsive.isSmallPhone(context) ? 42 : 46,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.all(Radius.circular(5.0)),
          ),
          child: Text(title!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: AppColors.whiteTemp,
                  fontSize: Responsive.fontSize(context, 14),
                  fontWeight: FontWeight.normal))),
      onPressed: () {
        onBtnSelected!();
      },
    );
  }
}

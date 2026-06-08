import 'package:flutter/cupertino.dart';

import '../Helper/Colors.dart';
import '../Helper/responsive.dart';

class CustomButton extends StatefulWidget {
  String? textt;

  CustomButton({Key? key, this.textt}) : super(key: key);

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: Responsive.isSmallPhone(context) ? 46 : 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            '${widget.textt.toString()}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.whiteTemp,
              fontSize: Responsive.fontSize(context, 13),
            ),
          ),
        ),
      ),
    );
  }
}

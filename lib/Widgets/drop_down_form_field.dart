import 'package:flutter/material.dart';

class AnimatedDropdownFormField<T> extends FormField<T> {
  AnimatedDropdownFormField({
    Key? key,
    required List<T> items,
    required Widget Function(T value) itemBuilder,
    T? value,
    String? hintText,
    String? Function(T?)? validator,
    required void Function(T?) onChanged,
    double itemHeight = 40,
    double menuMaxHeight = 300,
    BorderRadius menuBorderRadius = const BorderRadius.all(Radius.circular(14)),
    BoxDecoration? menuDecoration,
    EdgeInsets contentPadding = const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 10,
    ),
    bool isExpanded = true,
    TextDirection textDirection = TextDirection.rtl,
    InputDecoration? decoration,
    Widget? suffixIcon,
    AlignmentGeometry fieldTextAlignment = AlignmentDirectional.centerEnd,
  }) : super(
         key: key,
         validator: validator,
         initialValue: value,
         builder: (FormFieldState<T> field) {
           return _AnimatedDropdownBody<T>(
             field: field,
             items: items,
             itemBuilder: itemBuilder,
             hintText: hintText,
             onChanged: onChanged,
             itemHeight: itemHeight,
             menuMaxHeight: menuMaxHeight,
             menuBorderRadius: menuBorderRadius,
             menuDecoration: menuDecoration,
             contentPadding: contentPadding,
             isExpanded: isExpanded,
             textDirection: textDirection,
             decoration: decoration,
             suffixIcon: suffixIcon,
             fieldTextAlignment: fieldTextAlignment,
           );
         },
       );
}

class _AnimatedDropdownBody<T> extends StatefulWidget {
  final FormFieldState<T> field;
  final List<T> items;
  final Widget Function(T) itemBuilder;
  final String? hintText;
  final void Function(T?) onChanged;
  final double itemHeight;
  final double menuMaxHeight;
  final BorderRadius menuBorderRadius;
  final BoxDecoration? menuDecoration;
  final EdgeInsets contentPadding;
  final bool isExpanded;
  final TextDirection textDirection;
  final InputDecoration? decoration;
  final Widget? suffixIcon;
  final AlignmentGeometry fieldTextAlignment;

  const _AnimatedDropdownBody({
    Key? key,
    required this.field,
    required this.items,
    required this.itemBuilder,
    required this.onChanged,
    this.hintText,
    required this.itemHeight,
    required this.menuMaxHeight,
    required this.menuBorderRadius,
    this.menuDecoration,
    required this.contentPadding,
    required this.isExpanded,
    required this.textDirection,
    this.decoration,
    this.suffixIcon,
    required this.fieldTextAlignment,
  }) : super(key: key);

  @override
  State<_AnimatedDropdownBody<T>> createState() =>
      _AnimatedDropdownBodyState<T>();
}

class _AnimatedDropdownBodyState<T> extends State<_AnimatedDropdownBody<T>>
    with SingleTickerProviderStateMixin {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _entry;
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<double> _scale;

  final _fieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(
      begin: 0.95,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
  }

  @override
  void dispose() {
    _removeOverlay();
    _controller.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_entry == null) {
      _showOverlay();
    } else {
      _removeOverlay();
    }
  }

  void _showOverlay() {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    _entry = OverlayEntry(
      builder: (_) {
        return Directionality(
          textDirection: widget.textDirection,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  onTap: _removeOverlay,
                  behavior: HitTestBehavior.translucent,
                ),
              ),
              CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: const Offset(0, 8),
                child: FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: _fieldWidth(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: widget.menuMaxHeight,
                        ),
                        child: Material(
                          elevation: 0,
                          color: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: widget.menuBorderRadius,
                            side: BorderSide(
                              color: Colors.black.withOpacity(.08),
                            ),
                          ),
                          child: Container(
                            decoration:
                                widget.menuDecoration ??
                                BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: widget.menuBorderRadius,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.07),
                                      blurRadius: 18,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                            child: ClipRRect(
                              borderRadius: widget.menuBorderRadius,
                              child: ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                shrinkWrap: true,
                                itemCount: widget.items.length,
                                separatorBuilder: (_, __) => Divider(
                                  height: 1,
                                  color: Colors.black.withOpacity(.05),
                                ),
                                itemBuilder: (ctx, i) {
                                  final val = widget.items[i];
                                  final selected = widget.field.value == val;
                                  return InkWell(
                                    onTap: () {
                                      widget.field.didChange(val);
                                      widget.onChanged(val);
                                      _removeOverlay();
                                    },
                                    child: Container(
                                      height: widget.itemHeight,
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsetsDirectional.only(
                                        start: 14,
                                        end: 14,
                                      ),
                                      decoration: selected
                                          ? BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.centerRight,
                                                end: Alignment.centerLeft,
                                                colors: [
                                                  Colors.red.withOpacity(.06),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            )
                                          : null,
                                      child: DefaultTextStyle(
                                        style: TextStyle(
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                        child: Row(
                                          textDirection: widget.textDirection,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                val.toString(),
                                                textAlign: TextAlign.right,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (selected)
                                              const Icon(
                                                Icons.check_rounded,
                                                size: 18,
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    overlay.insert(_entry!);
    _controller.forward();
  }

  void _removeOverlay() async {
    await _controller.reverse();
    _entry?.remove();
    _entry = null;
  }

  double _fieldWidth() {
    final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    return box?.size.width ?? 240;
  }

  @override
  Widget build(BuildContext context) {
    final hasValue = widget.field.value != null;

    // نقلّل أثر الأيقونة عشان ما تزقّش النص لليسار
    final dec = (widget.decoration ?? const InputDecoration(border: OutlineInputBorder()))
        .copyWith(
      isDense: true,
      errorText: widget.field.errorText,
      prefixIcon: null,
      suffixIcon: widget.suffixIcon ?? const Icon(Icons.keyboard_arrow_down_rounded, size: 22),
      suffixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      hintStyle: TextStyle()
    );

    return Directionality(
      textDirection: widget.textDirection,
      child: CompositedTransformTarget(
        link: _layerLink,
        child: GestureDetector(
          onTap: _toggleMenu,
          child: InputDecorator(
            key: _fieldKey,
            decoration: dec,
            isEmpty: !hasValue,
            textAlignVertical: TextAlignVertical.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Flexible(
                  child: hasValue
                      ? DefaultTextStyle.merge(
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    child: widget.itemBuilder(widget.field.value as T),
                  )
                      : Text(
                    widget.hintText ?? '',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }}

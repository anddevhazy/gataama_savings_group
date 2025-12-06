import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// App bar variant types for different screen contexts
enum CustomAppBarVariant {
  /// Standard app bar with title and actions
  standard,

  /// App bar with back button for navigation
  withBackButton,

  /// App bar with search functionality
  withSearch,

  /// Transparent app bar for overlays
  transparent,

  /// App bar with custom leading widget
  custom,
}

/// Custom app bar widget for financial group management app
/// Implements clean, professional design with contextual actions
/// Follows Material 3 design with subtle elevation
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// App bar title text
  final String? title;

  /// Custom title widget (overrides title text)
  final Widget? titleWidget;

  /// App bar variant type
  final CustomAppBarVariant variant;

  /// Leading widget (overrides default based on variant)
  final Widget? leading;

  /// Action widgets displayed on the right
  final List<Widget>? actions;

  /// Whether to show elevation shadow
  final bool showElevation;

  /// Custom background color (overrides theme)
  final Color? backgroundColor;

  /// Custom foreground color for text and icons (overrides theme)
  final Color? foregroundColor;

  /// Whether to center the title
  final bool centerTitle;

  /// Callback when back button is pressed
  final VoidCallback? onBackPressed;

  /// Search query callback for search variant
  final Function(String query)? onSearch;

  /// Initial search query for search variant
  final String? initialSearchQuery;

  /// Custom height for the app bar
  final double? height;

  /// Whether to show bottom border
  final bool showBottomBorder;

  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.variant = CustomAppBarVariant.standard,
    this.leading,
    this.actions,
    this.showElevation = true,
    this.backgroundColor,
    this.foregroundColor,
    this.centerTitle = false,
    this.onBackPressed,
    this.onSearch,
    this.initialSearchQuery,
    this.height,
    this.showBottomBorder = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(height ?? kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appBarTheme = theme.appBarTheme;

    final effectiveBackgroundColor = variant == CustomAppBarVariant.transparent
        ? Colors.transparent
        : (backgroundColor ?? appBarTheme.backgroundColor);

    final effectiveForegroundColor =
        foregroundColor ?? appBarTheme.foregroundColor;

    return AppBar(
      title: _buildTitle(context),
      leading: _buildLeading(context),
      actions: actions,
      backgroundColor: effectiveBackgroundColor,
      foregroundColor: effectiveForegroundColor,
      elevation: showElevation && variant != CustomAppBarVariant.transparent
          ? (appBarTheme.elevation ?? 2.0)
          : 0,
      centerTitle: centerTitle,
      systemOverlayStyle: _getSystemOverlayStyle(context),
      bottom: showBottomBorder ? _buildBottomBorder(context) : null,
      automaticallyImplyLeading: false,
    );
  }

  /// Builds the title widget based on variant
  Widget? _buildTitle(BuildContext context) {
    if (variant == CustomAppBarVariant.withSearch) {
      return _buildSearchField(context);
    }

    if (titleWidget != null) {
      return titleWidget;
    }

    if (title != null) {
      return Text(
        title!,
        style: Theme.of(context).appBarTheme.titleTextStyle,
      );
    }

    return null;
  }

  /// Builds the leading widget based on variant
  Widget? _buildLeading(BuildContext context) {
    if (leading != null) {
      return leading;
    }

    switch (variant) {
      case CustomAppBarVariant.withBackButton:
        return IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            HapticFeedback.lightImpact();
            if (onBackPressed != null) {
              onBackPressed!();
            } else {
              Navigator.of(context).pop();
            }
          },
          tooltip: 'Back',
        );

      case CustomAppBarVariant.standard:
      case CustomAppBarVariant.withSearch:
      case CustomAppBarVariant.transparent:
      case CustomAppBarVariant.custom:
        return null;
    }
  }

  /// Builds search field for search variant
  Widget _buildSearchField(BuildContext context) {
    final theme = Theme.of(context);

    return TextField(
      controller: TextEditingController(text: initialSearchQuery),
      onChanged: onSearch,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: foregroundColor ?? theme.appBarTheme.foregroundColor,
      ),
      decoration: InputDecoration(
        hintText: 'Search groups, members...',
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: (foregroundColor ?? theme.appBarTheme.foregroundColor)
              ?.withValues(alpha: 0.6),
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        prefixIcon: Icon(
          Icons.search,
          color: foregroundColor ?? theme.appBarTheme.foregroundColor,
        ),
        suffixIcon: initialSearchQuery != null && initialSearchQuery!.isNotEmpty
            ? IconButton(
                icon: Icon(
                  Icons.clear,
                  color: foregroundColor ?? theme.appBarTheme.foregroundColor,
                ),
                onPressed: () {
                  if (onSearch != null) {
                    onSearch!('');
                  }
                },
              )
            : null,
      ),
    );
  }

  /// Builds bottom border if enabled
  PreferredSize _buildBottomBorder(BuildContext context) {
    final theme = Theme.of(context);

    return PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: theme.dividerColor,
      ),
    );
  }

  /// Gets system overlay style based on background color
  SystemUiOverlayStyle _getSystemOverlayStyle(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor = variant == CustomAppBarVariant.transparent
        ? Colors.transparent
        : (backgroundColor ?? theme.appBarTheme.backgroundColor);

    // Determine if background is light or dark
    final isLight = effectiveBackgroundColor != null &&
        ThemeData.estimateBrightnessForColor(effectiveBackgroundColor) ==
            Brightness.light;

    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
      statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
    );
  }
}

/// Factory constructors for common app bar configurations
extension CustomAppBarFactory on CustomAppBar {
  /// Creates a standard app bar with title
  static CustomAppBar standard({
    required String title,
    List<Widget>? actions,
    bool centerTitle = false,
  }) {
    return CustomAppBar(
      title: title,
      variant: CustomAppBarVariant.standard,
      actions: actions,
      centerTitle: centerTitle,
    );
  }

  /// Creates an app bar with back button
  static CustomAppBar withBack({
    required String title,
    List<Widget>? actions,
    VoidCallback? onBackPressed,
  }) {
    return CustomAppBar(
      title: title,
      variant: CustomAppBarVariant.withBackButton,
      actions: actions,
      onBackPressed: onBackPressed,
    );
  }

  /// Creates an app bar with search functionality
  static CustomAppBar withSearch({
    required Function(String) onSearch,
    String? initialQuery,
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      variant: CustomAppBarVariant.withSearch,
      onSearch: onSearch,
      initialSearchQuery: initialQuery,
      actions: actions,
    );
  }

  /// Creates a transparent app bar for overlays
  static CustomAppBar transparent({
    Widget? leading,
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      variant: CustomAppBarVariant.transparent,
      leading: leading,
      actions: actions,
      showElevation: false,
    );
  }
}

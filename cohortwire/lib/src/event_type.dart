// The names are spelled as in the Cohortwire iOS SDK and the server expect them.
// ignore_for_file: constant_identifier_names

/// Events an app can send.
enum EventType {
  LOGIN,
  SIGN_UP,
  REGISTER,
  PURCHASE,
  ADD_TO_CART,
  ADD_TO_WISHLIST,
  INITIATE_CHECKOUT,
  START_TRIAL,
  SUBSCRIBE,
  LEVEL_START,
  LEVEL_COMPLETE,
  TUTORIAL_COMPLETE,
  SEARCH,
  VIEW_ITEM,
  VIEW_CONTENT,
  SHARE,

  /// Needs a `name`.
  CUSTOM,
}

/// Console verbosity of the native SDK. Filtering never changes SDK behaviour.
enum LogLevel { off, error, info, debug }

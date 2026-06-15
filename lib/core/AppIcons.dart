/// Centralized SVG icon paths for VersoMarket.
/// Use with flutter_svg: SvgPicture.asset(AppIcons.cart)
class AppIcons {
  AppIcons._();

  static const String _base = 'assets/svg';

  // ─── Navigation & Core ───────────────────────────────────────────────────
  static const String cart        = '$_base/cart_delete_icon.svg'; // re-used as cart
  static const String filter      = '$_base/product_filter_icon.svg';
  static const String user        = '$_base/user.svg';
  static const String lock        = '$_base/lock.svg';
  static const String copy        = '$_base/copy.svg';
  static const String cross       = '$_base/cross_icon.svg';
  static const String delete      = '$_base/delete.svg';
  static const String info        = '$_base/info_query.svg';

  // ─── Orders & Delivery ───────────────────────────────────────────────────
  static const String orderPlaced      = '$_base/order_placed_icon_timeline.svg';
  static const String orderConfirmed   = '$_base/order_confirmed_icon_timeline.svg';
  static const String preparingShip    = '$_base/prepareing_for_shipping_icon_timeline.svg';
  static const String onTheWay         = '$_base/on_the_way_icon_timeline.svg';
  static const String delivered        = '$_base/deliverd_icon_timeline.svg';
  static const String canceledOrder    = '$_base/canceled_icon_timeline.svg';
  static const String pauseTimeline    = '$_base/pause_icon_timeLine.svg';
  static const String resumeTimeline   = '$_base/resume_icon_timeline.svg';
  static const String truck            = '$_base/truck_image.svg';
  static const String deliveryTo       = '$_base/delivery_to.svg';
  static const String freeDelivery     = '$_base/free_delivery_icon.svg';
  static const String deliverymanCall  = '$_base/deliveryman_call_icon.svg';
  static const String billingTo        = '$_base/billing_to.svg';

  // ─── Payment & Wallet ────────────────────────────────────────────────────
  static const String paymentSelect    = '$_base/payment_method_select_icon.svg';
  static const String invoiceDownload  = '$_base/downlooad_invoice_icon.svg';
  static const String invoiceGuest     = '$_base/invoice_download_icon_guest.svg';
  static const String downloadFull     = '$_base/download_invoice.svg';
  static const String addCoupon        = '$_base/add_coupon_icon.svg';
  static const String noTransaction    = '$_base/no_transaction_Icon.svg';

  // ─── Support & Contact ───────────────────────────────────────────────────
  static const String support          = '$_base/support_icon.svg';
  static const String supportMessage   = '$_base/support_message_icon.svg';
  static const String mail             = '$_base/mail_icon.svg';
  static const String mailOtp          = '$_base/mail_otp.svg';
  static const String phoneOtp         = '$_base/phone_otp.svg';
  static const String storeChat        = '$_base/store_chat_icon.svg';

  // ─── Reviews & Profile ───────────────────────────────────────────────────
  static const String myReview         = '$_base/my_review_icon.svg';
  static const String myReviewWhite    = '$_base/my_review_icon_white.svg';
  static const String verified         = '$_base/verified_svg.svg';
  static const String notVerified      = '$_base/not_verified_svg.svg';
  static const String vendorIcon       = '$_base/vendor_icon.svg';
  static const String sellerPlaceholder = '$_base/seller_placeholder.svg';
  static const String uploadImage      = '$_base/upload_image_icon.svg';
  static const String fromGallery      = '$_base/from_gallery.svg';
  static const String openCamera       = '$_base/open_camera.svg';

  // ─── Empty States ────────────────────────────────────────────────────────
  static const String noOrder          = '$_base/no_order.svg';
  static const String noProduct        = '$_base/no_product.svg';
  static const String noWishlist       = '$_base/no_wishlist.svg';
  static const String noAddress        = '$_base/no_address.svg';
  static const String noNotification   = '$_base/no_notification.svg';
  static const String noCoupon         = '$_base/no_coupon.svg';

  // ─── Misc ────────────────────────────────────────────────────────────────
  static const String calendar         = '$_base/calendar_icon.svg';
  static const String blog             = '$_base/blog_icon.svg';
  static const String shopLocation     = '$_base/shop_location_icon.svg';
  static const String savedAddress     = '$_base/saved_address_location_icon.svg';
  static const String productDownload  = '$_base/product_download_icon.svg';
  static const String orderSuccess     = '$_base/order_success_icon.svg';
  static const String refundRequest    = '$_base/view_refund_request_icon.svg';
  static const String logo             = '$_base/6valley_logo.svg';
  static const String deliverymanPh    = '$_base/deliveryman_placeholder.svg';
}

// API yanıt modelleri. Para tutarları kuruş cinsinden tam sayıdır.

typedef Json = Map<String, dynamic>;

DateTime? _date(Object? v) => v == null ? null : DateTime.parse(v as String).toLocal();

class Me {
  Me.fromJson(Json j)
      : id = j['id'] as String,
        email = j['email'] as String,
        name = j['name'] as String,
        phone = j['phone'] as String?,
        phoneVerified = j['phoneVerified'] as bool,
        avatarUrl = j['avatarUrl'] as String?,
        city = j['city'] as String?,
        district = j['district'] as String?,
        role = j['role'] as String,
        createdAt = _date(j['createdAt'])!;
  final String id, email, name, role;
  final String? phone, avatarUrl, city, district;
  final bool phoneVerified;
  final DateTime createdAt;
  bool get isAdmin => role == 'ADMIN';
}

class Category {
  Category.fromJson(Json j)
      : id = j['id'] as String,
        slug = j['slug'] as String,
        name = j['name'] as String,
        icon = j['icon'] as String?,
        children = ((j['children'] as List?) ?? const []).map((c) => Category.fromJson(c as Json)).toList();
  final String id, slug, name;
  final String? icon;
  final List<Category> children;
}

class ListingCard {
  ListingCard.fromJson(Json j)
      : id = j['id'] as String,
        title = j['title'] as String,
        type = j['type'] as String,
        price = j['price'] as int?,
        condition = j['condition'] as String,
        ageMinMonths = j['ageMinMonths'] as int,
        ageMaxMonths = j['ageMaxMonths'] as int,
        size = j['size'] as String?,
        city = j['city'] as String,
        district = j['district'] as String,
        distanceKm = (j['distanceKm'] as num?)?.toDouble(),
        photoUrl = j['photoUrl'] as String?,
        status = j['status'] as String,
        isBoosted = j['isBoosted'] as bool? ?? false,
        isFavorite = j['isFavorite'] as bool? ?? false,
        createdAt = _date(j['createdAt'])!;
  final String id, title, type, condition, city, district, status;
  final int? price;
  final int ageMinMonths, ageMaxMonths;
  final String? size, photoUrl;
  final double? distanceKm;
  final bool isBoosted, isFavorite;
  final DateTime createdAt;
  bool get isGift => type == 'GIFT';
}

class SellerSummary {
  SellerSummary.fromJson(Json j)
      : id = j['id'] as String,
        name = j['name'] as String,
        avatarUrl = j['avatarUrl'] as String?,
        phoneVerified = j['phoneVerified'] as bool? ?? false,
        memberSince = _date(j['memberSince'])!,
        rating = (j['rating'] as num?)?.toDouble(),
        reviewCount = j['reviewCount'] as int? ?? 0;
  final String id, name;
  final String? avatarUrl;
  final bool phoneVerified;
  final DateTime memberSince;
  final double? rating;
  final int reviewCount;
}

class ListingDetail extends ListingCard {
  ListingDetail.fromJson(super.j)
      : description = j['description'] as String,
        negotiable = j['negotiable'] as bool? ?? false,
        gender = j['gender'] as String,
        brand = j['brand'] as String?,
        delivery = j['delivery'] as String,
        viewCount = j['viewCount'] as int? ?? 0,
        giftRequestCount = j['giftRequestCount'] as int?,
        myGiftRequestStatus = j['myGiftRequestStatus'] as String?,
        isOwner = j['isOwner'] as bool? ?? false,
        boostedUntil = _date(j['boostedUntil']),
        photos = ((j['photos'] as List?) ?? const []).map((p) => (p as Json)['url'] as String).toList(),
        categoryName = (j['category'] as Json)['name'] as String,
        seller = SellerSummary.fromJson(j['seller'] as Json),
        super.fromJson();
  final String description, gender, delivery, categoryName;
  final String? brand, myGiftRequestStatus;
  final bool negotiable, isOwner;
  final int viewCount;
  final int? giftRequestCount;
  final DateTime? boostedUntil;
  final List<String> photos;
  final SellerSummary seller;
}

class ListingPage {
  ListingPage.fromJson(Json j)
      : featured = ((j['featured'] as List?) ?? const []).map((e) => ListingCard.fromJson(e as Json)).toList(),
        items = (j['items'] as List).map((e) => ListingCard.fromJson(e as Json)).toList(),
        nextCursor = j['nextCursor'] as String?;
  final List<ListingCard> featured, items;
  final String? nextCursor;
}

class UserLite {
  UserLite.fromJson(Json j)
      : id = j['id'] as String,
        name = j['name'] as String,
        avatarUrl = j['avatarUrl'] as String?;
  final String id, name;
  final String? avatarUrl;
}

class ChatMessage {
  ChatMessage.fromJson(Json j)
      : id = j['id'] as String,
        conversationId = j['conversationId'] as String,
        senderId = j['senderId'] as String,
        text = j['text'] as String?,
        imageUrl = j['imageUrl'] as String?,
        readAt = _date(j['readAt']),
        createdAt = _date(j['createdAt'])!;
  final String id, conversationId, senderId;
  final String? text, imageUrl;
  final DateTime? readAt;
  final DateTime createdAt;
}

class Conversation {
  Conversation.fromJson(Json j)
      : id = j['id'] as String,
        role = j['role'] as String,
        otherUser = UserLite.fromJson(j['otherUser'] as Json),
        listingId = (j['listing'] as Json)['id'] as String,
        listingTitle = (j['listing'] as Json)['title'] as String,
        listingType = (j['listing'] as Json)['type'] as String,
        listingPrice = (j['listing'] as Json)['price'] as int?,
        listingStatus = (j['listing'] as Json)['status'] as String,
        listingPhoto = (j['listing'] as Json)['photoUrl'] as String?,
        lastMessage = j['lastMessage'] == null ? null : ChatMessage.fromJson(j['lastMessage'] as Json),
        unreadCount = j['unreadCount'] as int? ?? 0;
  final String id, role, listingId, listingTitle, listingType, listingStatus;
  final UserLite otherUser;
  final int? listingPrice;
  final String? listingPhoto;
  final ChatMessage? lastMessage;
  final int unreadCount;
}

class GiftRequest {
  GiftRequest.fromJson(Json j)
      : id = j['id'] as String,
        status = j['status'] as String,
        note = j['note'] as String,
        createdAt = _date(j['createdAt'])!,
        requesterName = (j['requester'] as Json?)?['name'] as String?,
        requesterVerified = (j['requester'] as Json?)?['phoneVerified'] as bool? ?? false,
        requesterRating = ((j['requester'] as Json?)?['rating'] as num?)?.toDouble(),
        requesterDistrict = (j['requester'] as Json?)?['district'] as String?;
  final String id, status, note;
  final DateTime createdAt;
  final String? requesterName, requesterDistrict;
  final bool requesterVerified;
  final double? requesterRating;
}

class Order {
  Order.fromJson(Json j)
      : id = j['id'] as String,
        role = j['role'] as String,
        status = j['status'] as String,
        listingId = (j['listing'] as Json?)?['id'] as String?,
        listingTitle = (j['listing'] as Json?)?['title'] as String? ?? '',
        listingPhoto = (j['listing'] as Json?)?['photoUrl'] as String?,
        itemPrice = j['itemPrice'] as int,
        shippingFee = j['shippingFee'] as int,
        totalAmount = j['totalAmount'] as int,
        commissionAmount = j['commissionAmount'] as int?,
        sellerPayout = j['sellerPayout'] as int?,
        deliveryMethod = j['deliveryMethod'] as String,
        trackingCode = j['trackingCode'] as String?,
        createdAt = _date(j['createdAt'])!;
  final String id, role, status, listingTitle, deliveryMethod;
  final String? listingId, listingPhoto, trackingCode;
  final int itemPrice, shippingFee, totalAmount;
  final int? commissionAmount, sellerPayout;
  final DateTime createdAt;
  bool get isSeller => role == 'SELLER';
}

class BoostPackage {
  BoostPackage.fromJson(Json j)
      : code = j['code'] as String,
        name = j['name'] as String,
        days = j['days'] as int,
        price = j['price'] as int;
  final String code, name;
  final int days, price;
}

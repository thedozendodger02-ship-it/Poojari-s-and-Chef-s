import 'package:material_ui/material_ui.dart';

import '../logic/rules.dart';
import '../logic/location.dart';
import '../models/models.dart';
import 'app_localizations.dart';
import 'areas.dart';

export 'app_localizations.dart';

extension L10nX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);
  bool get isTelugu => Localizations.localeOf(this).languageCode == 'te';
}

extension TypeL on ProviderType {
  String tr(AppLocalizations l) => this == ProviderType.poojari ? l.typePoojari : l.typeChef;
}

extension RoleL on UserRole {
  String tr(AppLocalizations l) => switch (this) {
        UserRole.customer => l.roleCustomer,
        UserRole.provider => l.roleProvider,
        UserRole.admin => l.roleAdmin,
        UserRole.superAdmin => l.roleSuperAdmin,
      };
}

extension BookingStatusL on BookingStatus {
  String tr(AppLocalizations l) => switch (this) {
        BookingStatus.pending => l.stPending,
        BookingStatus.confirmed => l.stConfirmed,
        BookingStatus.declined => l.stDeclined,
        BookingStatus.inAuction => l.stInAuction,
        BookingStatus.won => l.stWon,
        BookingStatus.lost => l.stLost,
        BookingStatus.cancelled => l.stCancelled,
      };
}

extension EmergencyStatusL on EmergencyStatus {
  String tr(AppLocalizations l) => switch (this) {
        EmergencyStatus.open => l.emOpen,
        EmergencyStatus.accepted => l.emAccepted,
        EmergencyStatus.cancelled => l.emCancelled,
        EmergencyStatus.expired => l.emExpired,
      };
}

String dayLabel(AppLocalizations l, String day) => switch (day) {
      'Mon' => l.dayMon,
      'Tue' => l.dayTue,
      'Wed' => l.dayWed,
      'Thu' => l.dayThu,
      'Fri' => l.dayFri,
      'Sat' => l.daySat,
      _ => l.daySun,
    };

/// Area names are stored in English; shown in Telugu when chosen.
String areaName(BuildContext context, String area) =>
    context.isTelugu ? (areaNamesTe[area] ?? area) : area;

/// Messages from the server and the rules are written in English; show them
/// in the user's language. Unknown messages are shown as they are.
String localizeMessage(AppLocalizations l, String msg) {
  RegExpMatch? m(String pattern) => RegExp(pattern).firstMatch(msg);
  if (msg.startsWith('Sign in')) return l.msgSignIn;
  if (msg.startsWith('Phone numbers, emails and links')) return l.noContactMsg;
  if (msg.startsWith('The only super admin cannot delete')) return l.msgOnlySuperDelete;
  if (msg.startsWith('Demo mode: nothing is deleted')) return l.msgDemoDelete;
  if (msg.startsWith('The poojari sets his own dakshina')) return l.msgOwnDakshina;
  if (msg.startsWith('Approval needs at least one pooja')) return l.msgNeedPooja;
  if (msg.startsWith('Set your emergency dakshina')) return l.msgSetEmergencyDakshina;
  if (msg.startsWith('This can be marked done')) return l.msgDoneAfter;
  if (msg.startsWith('For a function within 12 hours')) return l.msgUseEmergency;
  if (msg.startsWith('Pick a date within a year')) return l.msgWithinYear;
  if (msg.startsWith('Notes can be up to 500')) return l.msgNotes500;
  if (msg.startsWith('You already have 3 open requests to poojaris')) return l.msgThreeAsks;
  if (msg.startsWith('No poojari is free')) return l.msgNoPoojariFree;
  if (msg.startsWith('This request was not sent to you')) return l.msgNotSentToYou;
  if (msg.startsWith('The reply time has ended')) return l.msgReplyEnded;
  if (msg.startsWith('Enter the dakshina for at least one')) return l.msgDakshinaOnePooja;
  if (msg.startsWith('Enter your dakshina') || msg.startsWith('Enter the dakshina')) return l.msgEnterDakshina;
  if (msg.startsWith('Reply not found')) return l.msgRequestClosed;
  if (msg.startsWith('This poojari is no longer free')) return l.msgPoojariNoLongerFree;
  if (msg.startsWith('Bidding has ended')) return l.msgBiddingEnded;
  if (msg.startsWith('Chefs are booked through')) return l.msgChefsViaRequest;
  if (msg.startsWith('Choose the pooja')) return l.choosePooja;
  if (msg.startsWith('This poojari does not perform')) return l.msgNoSuchPooja;
  if (msg.startsWith('The poojari is not available')) return l.msgPoojariUnavailable;
  if (msg.startsWith('This time is already booked')) return l.timeTakenWarn;
  if (m(r'^The minimum is (₹[\d,]+)') case final r?) return l.msgMinPlate(r[1]!);
  if (msg.startsWith('The quote deadline has passed')) return l.msgDeadlinePassed;
  if (msg.startsWith('You were not asked to quote')) return l.msgNotInvited;
  if (msg.startsWith('This request is closed')) return l.msgRequestClosed;
  if (msg.startsWith('Only Pure Satvik chefs')) return l.msgOnlySatvik;
  if (msg.startsWith('The deadline can be extended only once')) return l.msgExtendOnce;
  if (msg.startsWith('The deadline cannot go past')) return l.msgPastFunction;
  if (msg.startsWith('Enter the number of plates')) return l.msgPlates;
  if (msg.startsWith('Enter the number of guests')) return l.guestsRequired;
  if (msg.startsWith('Enter the function type')) return l.msgFunctionType;
  if (msg.startsWith('The quote deadline must end')) return l.msgDeadlineBeforeFunction;
  if (msg.startsWith('Select at least one item')) return l.msgSelectItem;
  if (msg.startsWith('Some items do not suit')) return l.msgItemsFood;
  if (msg.startsWith('Select at least one chef')) return l.msgSelectChef;
  if (msg.startsWith('Select up to 20')) return l.msgUpTo20;
  if (msg.startsWith('Some selected chefs')) return l.msgChefsNotFree;
  if (msg.startsWith('This chef is no longer free')) return l.msgChefNoLongerFree;
  if (msg.startsWith('You already have 5 open cooking')) return l.msgFiveRequests;
  if (msg.startsWith('You can rate after')) return l.msgRateAfter;
  if (msg.startsWith('You can add up to 12')) return l.msgTwelvePhotos;
  if (msg.startsWith('Enter an amount up to')) return l.msgAmountMax;
  if (msg.startsWith('Muhurtham day dakshina must')) return l.msgMuhurthamLow;
  if (msg.startsWith('This is more plates')) return l.msgMorePlates;
  if (msg.startsWith('Set your emergency rate')) return l.msgSetRate;
  if (msg.startsWith('You have declined')) return l.msgYouDeclined;
  if (msg.startsWith('This provider is not available')) return l.msgProviderUnavailable;
  if (msg.startsWith('Pick a')) return l.msgPickFuture;
  if (m(r'^Emergency requests are for the next (\d+) hours') case final r?) return l.msgEmergencyWindow(r[1]!);
  if (msg.startsWith('You already have 3 open')) return l.msgTooMany;
  if (msg.startsWith('Only verified providers')) return l.msgOnlyVerified;
  if (msg.startsWith('Turn on emergency availability')) return l.msgTurnOn;
  if (msg.startsWith('This request has already been taken')) return l.msgTaken;
  if (m(r'^Your emergency price (₹[\d,]+) is above .* budget of (₹[\d,]+)') case final r?) {
    return l.msgOverBudget(r[1]!, r[2]!);
  }
  if (msg.startsWith('Only open requests can be cancelled')) return l.msgOnlyOpenCancel;
  if (msg.startsWith('Request not found or already answered')) return l.msgAnswered;
  if (msg.startsWith('This booking cannot be cancelled')) return l.msgCannotCancel;
  if (msg.startsWith('Only the super admin')) return l.msgOnlySuper;
  if (msg.startsWith('Admins only')) return l.msgAdminsOnly;
  if (msg.startsWith('You cannot change your own role')) return l.msgOwnRole;
  if (msg.startsWith('This is your own number')) return l.msgOwnNumber;
  if (msg.startsWith('This number is already registered')) return l.msgNumberTaken;
  if (msg.startsWith('You can register up to 10')) return l.msgTenPerDay;
  if (msg.startsWith('Location must be in India')) return l.msgLocationIndia;
  if (msg.startsWith('Approval needs a photo')) return l.msgNeedPhoto;
  if (msg.startsWith('Approval needs an ID')) return l.msgNeedId;
  if (msg.startsWith('Approval needs the location')) return l.msgNeedLocation;
  if (msg.startsWith('Call the provider to confirm')) return l.msgCallFirst;
  if (msg.startsWith('Only earned rewards')) return l.msgOnlyEarnedPaid;
  if (msg.startsWith('This reward cannot be cancelled')) return l.msgCannotCancelReward;
  if (msg.startsWith('Emergency availability needs')) return l.msgNeedsApp;
  if (msg.startsWith('Enter a valid 10-digit')) return l.invalidPhone;
  if (msg.startsWith('Enter a UPI ID')) return l.upiInvalid;
  if (msg.startsWith('Enter the name')) return l.msgEnterName;
  if (msg.startsWith('Enter the expected fee')) return l.msgEnterFee;
  if (msg.startsWith('Add a photo')) return l.msgAddPhoto;
  if (msg.startsWith('Upload the ID')) return l.msgUploadId;
  if (msg.startsWith('Could not') || msg.startsWith('Something went wrong')) return l.genericError;
  return msg;
}

/// Rule check messages for the rates form.
String? localizedRulesProblem(AppLocalizations l, AppRules r) {
  final p = r.problem();
  return p == null ? null : l.msgBadRates(p);
}

/// Turns a failed GPS capture into a message.
String locationMessage(AppLocalizations l, LocationProblem p) => switch (p) {
      LocationProblem.serviceOff => l.locServiceOff,
      LocationProblem.denied => l.locDenied,
      LocationProblem.deniedForever => l.locDeniedForever,
      LocationProblem.failed => l.locFailed,
    };

extension ReferralStatusL on ReferralStatus {
  String tr(AppLocalizations l) => switch (this) {
        ReferralStatus.pending => l.rwPending,
        ReferralStatus.earned => l.rwEarned,
        ReferralStatus.paid => l.rwPaid,
        ReferralStatus.cancelled => l.rwCancelled,
      };
}

extension FoodTypeL on FoodType {
  String tr(AppLocalizations l) => switch (this) {
        FoodType.satvik => l.foodSatvik,
        FoodType.veg => l.foodVeg,
        FoodType.nonveg => l.foodNonveg,
      };
  String help(AppLocalizations l) => switch (this) {
        FoodType.satvik => l.foodSatvikHelp,
        FoodType.veg => l.foodVegHelp,
        FoodType.nonveg => l.foodNonvegHelp,
      };
}

extension ChefRequestStatusL on ChefRequestStatus {
  String tr(AppLocalizations l) => switch (this) {
        ChefRequestStatus.open => l.crOpen,
        ChefRequestStatus.booked => l.crBooked,
        ChefRequestStatus.cancelled => l.crCancelled,
        ChefRequestStatus.expired => l.crExpired,
      };
}

extension InviteStatusL on InviteStatus {
  String tr(AppLocalizations l) => switch (this) {
        InviteStatus.invited => l.invInvited,
        InviteStatus.quoted => l.invQuoted,
        InviteStatus.declined => l.invDeclined,
        InviteStatus.selected => l.invSelected,
        InviteStatus.notSelected => l.invNotSelected,
      };

  /// Poojari screens: "reply", never "quote".
  String trPoojari(AppLocalizations l) => switch (this) {
        InviteStatus.invited => l.prInvited,
        InviteStatus.quoted => l.prReplied,
        InviteStatus.declined => l.prDeclined,
        InviteStatus.selected => l.prSelected,
        InviteStatus.notSelected => l.prNotSelected,
      };
}

/// What a quote includes besides cooking, as short labels.
List<String> includesLabels(AppLocalizations l, QuoteIncludes i) => [
      if (i.groceries) l.incGroceries,
      if (i.vessels) l.incVessels,
      if (i.servingStaff) l.incStaff,
      if (i.cleaning) l.incCleaning,
      if (i.leavesPlates) l.incLeaves,
    ];

/// The text of an in-app notification, in the user's language.
/// [poojaName] turns a pooja key into its name.
String notificationText(AppLocalizations l, AppNotification n, String Function(String?) poojaName) {
  final p = n.params;
  String str(String k) => '${p[k] ?? ''}';
  int whole(String k) => (p[k] as num?)?.toInt() ?? 0;
  String when(String k) {
    final v = p[k];
    final t = v is String ? DateTime.tryParse(v)?.toLocal() : null;
    return t == null ? '' : formatSlot(t);
  }
  return switch (n.kind) {
    'booking_new' => l.nBookingNew(poojaName(p['pooja'] as String?), when('slot')),
    'booking_confirmed' => l.nBookingConfirmed(str('provider'), when('slot')),
    'booking_declined' => l.nBookingDeclined(str('provider'), when('slot')),
    'booking_cancelled' => l.nBookingCancelled(when('slot')),
    'provider_left' => l.nProviderLeft(str('provider'), when('slot')),
    'extra_dakshina' => l.nExtraDakshina(formatInr(whole('amount'))),
    'chef_request_new' => l.nChefRequestNew(str('function'), whole('plates'), when('slot')),
    'quote_received' => l.nQuoteReceived(str('chef'), str('function')),
    'deadline_extended' => l.nDeadlineExtended(str('function'), when('deadline')),
    'chef_selected' => l.nChefSelected(str('function'), when('slot'), formatInr(whole('total'))),
    'chef_not_selected' => l.nChefNotSelected(str('function')),
    'chef_request_cancelled' => l.nChefRequestCancelled(str('function')),
    'emergency_accepted' => l.nEmergencyAccepted(str('provider'), formatInr(whole('price'))),
    'poojari_request_new' => l.nAskNew(poojaName(p['pooja'] as String?), when('slot')),
    'poojari_reply' => l.nAskReply(str('poojari'), poojaName(p['pooja'] as String?)),
    'poojari_selected' => l.nAskSelected(poojaName(p['pooja'] as String?), when('slot'), formatInr(whole('dakshina'))),
    'poojari_not_selected' => l.nAskNotSelected(poojaName(p['pooja'] as String?)),
    'poojari_request_cancelled' => l.nAskCancelled(poojaName(p['pooja'] as String?)),
    _ => n.kind,
  };
}

import 'package:material_ui/material_ui.dart';

import '../logic/auction_rules.dart';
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

/// "Family in Ravindra Nagar" / "You" from the server, in the user's language.
String bidderLabel(BuildContext context, Bid b) {
  if (b.isMine) return context.l.you;
  const prefix = 'Family in ';
  return b.bidder.startsWith(prefix) ? context.l.familyIn(areaName(context, b.bidder.substring(prefix.length))) : b.bidder;
}

/// Messages from the server and the rules are written in English; show them
/// in the user's language. Unknown messages are shown as they are.
String localizeMessage(AppLocalizations l, String msg) {
  RegExpMatch? m(String pattern) => RegExp(pattern).firstMatch(msg);
  if (msg.startsWith('Sign in')) return l.msgSignIn;
  if (msg.startsWith('Bidding for this slot has closed')) return l.msgBiddingClosed;
  if (msg.startsWith('Only families who requested')) return l.msgOnlyRequesters;
  if (msg.startsWith('You are already the top bidder')) return l.msgAlreadyTop;
  if (m(r'^Bid at least (₹[\d,]+)') case final r?) return l.msgBidAtLeast(r[1]!);
  if (m(r'^That is over (\d+)') case final r?) return l.msgTypo(r[1]!);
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
  if (m(r'you pay (\d+)% to hold') case final r? when msg.startsWith('Request sent')) return l.requestSent(int.parse(r[1]!));
  if (msg.startsWith('This slot is in high demand')) return l.slotNowAuction;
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
String? localizedRulesProblem(AppLocalizations l, AuctionRules r) {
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

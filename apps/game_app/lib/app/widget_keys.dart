import 'package:flutter/widgets.dart';

/// Stable, locale-independent identifiers for widgets that integration
/// tests need to find. Translated display text is not a safe test
/// selector — it changes with the device/simulator locale (see
/// `integration_test/app_test.dart`) — so tests should find these
/// widgets by key instead.
const languageSelectorButtonKey = Key('language_selector_button');
const continueAsGuestButtonKey = Key('continue_as_guest_button');
const homeScreenKey = Key('home_screen');
const homeProfileHeaderCardKey = Key('home_profile_header_card');
const homeDailyGameCardKey = Key('home_daily_game_card');
const homePlayNowButtonKey = Key('home_play_now_button');
const homeWalletClusterKey = Key('home_wallet_cluster');
const homeEnergyStripKey = Key('home_energy_strip');
const homeModeSelectorKey = Key('home_mode_selector');
const insufficientEnergySheetKey = Key('insufficient_energy_sheet');
const marketTicketSectionKey = Key('market_ticket_section');
const tournamentJoinButtonKey = Key('tournament_join_button');

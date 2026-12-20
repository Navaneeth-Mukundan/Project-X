/// Words for the Help and About pages. Explains, never advises.
class FaqItem {
  const FaqItem(this.question, this.answer);
  final String question, answer;
}

const faqItems = [
  FaqItem(
    'Why are prices 15 minutes late?',
    'Live prices cost money, so Project X shows prices that are delayed by 15 minutes. '
        'Every price says so and shows when it was last updated. Alerts can be up to 15 minutes late for the same reason.',
  ),
  FaqItem(
    'Where do the numbers come from?',
    'From exchange filings and market data providers. Every number shows its source and the time it was last true. '
        'Open About, then How our data works, to read more.',
  ),
  FaqItem(
    'What is a red flag?',
    'A sign in a company\'s filings that is worth a closer look, such as promoter shares being pledged or debt rising fast. '
        'A flag is a prompt to read more. It is not a verdict on the company.',
  ),
  FaqItem(
    'Does Project X tell me what to buy or sell?',
    'No. Project X explains companies in plain words. It does not give investment advice.',
  ),
  FaqItem(
    'Why did I not get a notification?',
    'Check that notifications are on for Project X in your phone settings, and that the kind you want is on under Profile, '
        'then Notifications. Alerts and pushes also need a verified email, and quiet hours hold them back.',
  ),
  FaqItem(
    'How do I delete my account?',
    'Open Profile and choose Delete account at the bottom. We remove your account, watchlist and alerts.',
  ),
];

const dataExplainer = [
  ('Where it comes from', 'Prices come from the NSE and BSE through our data provider. Company numbers come from filings that companies submit to the exchanges.'),
  ('How fresh it is', 'Prices are delayed by 15 minutes. Company numbers change when a new filing is out, mostly every quarter.'),
  ('How to read a number', 'Each number shows its source, the time it was last true and, where it matters, its basis: TTM or a financial year, consolidated or standalone.'),
  ('When we cannot reach the data', 'The app shows the last good numbers it saved, with the time they were saved, and never a blank card or a made-up number.'),
];

const disclaimerText =
    'Project X explains companies. It doesn\'t tell you what to buy or sell. Not investment advice. '
    'Numbers come from public filings and market data and may be late or wrong. Check the source before you decide anything.';

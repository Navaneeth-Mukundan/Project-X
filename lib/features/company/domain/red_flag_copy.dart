/// Plain-words explainers for red-flag detail sheets. Explain, never advise.
class RedFlagCopy {
  const RedFlagCopy(this.what, this.why);
  final String what;
  final String why;
}

const _generic = RedFlagCopy(
  'A check we run on every company to spot things worth knowing about.',
  'It is one signal among many. Read it alongside the rest of the screen.',
);

const _copy = <String, RedFlagCopy>{
  'pledge': RedFlagCopy(
    'Promoters (the founders and big insiders) sometimes borrow money by pledging their shares as security.',
    'If the price falls a lot, lenders can take those shares and put them on the market, which can push the price down further.',
  ),
  'auditorChange': RedFlagCopy(
    'The company switched the firm that checks its accounts.',
    'Changes can be routine. Sometimes they follow a disagreement, so the reason in the filing matters.',
  ),
  'debtRising': RedFlagCopy(
    'The company\'s borrowing has grown quickly compared with earlier periods.',
    'More debt means bigger interest payments, and those come out before profit.',
  ),
  'promoterHolding': RedFlagCopy(
    'How much of the company the promoters own, and how that changed this quarter.',
    'A steady holding means insiders are staying invested. A falling one is worth knowing about.',
  ),
};

RedFlagCopy redFlagCopy(String key) => _copy[key] ?? _generic;

/// Glossary term each health card links to (real glossary arrives in M11).
String glossaryTermFor(String healthKey) => switch (healthKey) {
      'profit' => 'TTM',
      'debt' => 'Debt to equity',
      'valuation' => 'PE ratio',
      'dividends' => 'Dividend yield',
      _ => healthKey,
    };

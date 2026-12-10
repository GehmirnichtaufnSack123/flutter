import '../knowledge_model.dart';

// Quellen, die mehrere Module nutzen. Jede Angabe mit DOI, damit sie sich
// prüfen lässt.
// TODO(fachlich): Alle Quellen einmal gegen das Original prüfen (Seiten,
// Jahrgang, DOI), besonders die erstmals in M-F verwendeten.

const awmf2025 = KnowledgeSource(
  citation:
      'AWMF (2025): Leitlinie „Insomnie bei Erwachsenen“ – Update 2025, S3, AWMF-Register-Nr. 063-003, Version 2.0.',
  url: 'https://www.awmf.org/aktuelles/awmf-aktuell/insomnie-bei-erwachsenen',
);

const edinger2021 = KnowledgeSource(
  citation:
      'Edinger et al. (2021): Behavioral and psychological treatments for chronic insomnia disorder in adults: an American Academy of Sleep Medicine clinical practice guideline. J Clin Sleep Med 17(2), 255–262.',
  url: 'https://doi.org/10.5664/jcsm.8986',
);

const riemann2023 = KnowledgeSource(
  citation:
      'Riemann et al. (2023): The European Insomnia Guideline: An update on the diagnosis and treatment of insomnia 2023. J Sleep Res 32(6), e14035.',
  url: 'https://doi.org/10.1111/jsr.14035',
);

const borbely2016 = KnowledgeSource(
  citation:
      'Borbély et al. (2016): The two-process model of sleep regulation: a reappraisal. J Sleep Res 25(2), 131–143.',
  url: 'https://doi.org/10.1111/jsr.12371',
);

const ohayon2004 = KnowledgeSource(
  citation:
      'Ohayon et al. (2004): Meta-analysis of quantitative sleep parameters from childhood to old age in healthy individuals. Sleep 27(7), 1255–1273.',
  url: 'https://doi.org/10.1093/sleep/27.7.1255',
);

const watson2015 = KnowledgeSource(
  citation:
      'Watson et al. (2015): Recommended amount of sleep for a healthy adult: a joint consensus statement of the American Academy of Sleep Medicine and Sleep Research Society. J Clin Sleep Med 11(6), 591–592.',
  url: 'https://doi.org/10.5664/jcsm.4758',
);

const auger2015 = KnowledgeSource(
  citation:
      'Auger et al. (2015): Clinical Practice Guideline for the Treatment of Intrinsic Circadian Rhythm Sleep-Wake Disorders. J Clin Sleep Med 11(10), 1199–1236.',
  url: 'https://doi.org/10.5664/jcsm.5100',
);

const spielman1987 = KnowledgeSource(
  citation:
      'Spielman, Caruso & Glovinsky (1987): A behavioral perspective on insomnia treatment. Psychiatr Clin North Am 10(4), 541–553.',
  url: 'https://pubmed.ncbi.nlm.nih.gov/3332317/',
);

const maurer2018 = KnowledgeSource(
  citation:
      'Maurer, Espie & Kyle (2018): How does sleep restriction therapy for insomnia work? A systematic review of mechanistic evidence and the introduction of the Triple-R model. Sleep Med Rev 42, 127–138.',
  url: 'https://www.phc.ox.ac.uk/publications/867654',
);

const maurer2021 = KnowledgeSource(
  citation:
      'Maurer et al. (2021): The clinical effects of sleep restriction therapy for insomnia: A meta-analysis of randomised controlled trials. Sleep Med Rev.',
  url: 'https://pubmed.ncbi.nlm.nih.gov/33984745/',
);

const kyle2014 = KnowledgeSource(
  citation:
      'Kyle et al. (2014): Sleep restriction therapy for insomnia is associated with reduced objective total sleep time, increased daytime somnolence, and objectively impaired vigilance. Sleep 37(2), 229–237.',
  url: 'https://doi.org/10.5665/sleep.3386',
);

const harvey2002 = KnowledgeSource(
  citation:
      'Harvey (2002): A cognitive model of insomnia. Behav Res Ther 40(8), 869–893.',
  url: 'https://doi.org/10.1016/S0005-7967(01)00061-4',
);

const carneyWaters2006 = KnowledgeSource(
  citation:
      'Carney & Waters (2006): Effects of a structured problem-solving procedure on pre-sleep cognitive arousal in college students with insomnia. Behav Sleep Med 4(1), 13–28.',
  url: 'https://doi.org/10.1207/s15402010bsm0401_2',
);

const tang2007 = KnowledgeSource(
  citation:
      'Tang, Schmidt & Harvey (2007): Sleeping with the enemy: clock monitoring in the maintenance of insomnia. J Behav Ther Exp Psychiatry 38(1), 40–55.',
  url: 'https://doi.org/10.1016/j.jbtep.2005.07.004',
);

const drake2013 = KnowledgeSource(
  citation:
      'Drake et al. (2013): Caffeine effects on sleep taken 0, 3, or 6 hours before going to bed. J Clin Sleep Med 9(11), 1195–1200.',
  url: 'https://doi.org/10.5664/jcsm.3170',
);

const ebrahim2013 = KnowledgeSource(
  citation:
      'Ebrahim et al. (2013): Alcohol and sleep I: effects on normal sleep. Alcohol Clin Exp Res 37(4), 539–549.',
  url: 'https://doi.org/10.1111/acer.12006',
);

const stutz2019 = KnowledgeSource(
  citation:
      'Stutz, Eiholzer & Spengler (2019): Effects of evening exercise on sleep in healthy participants: a systematic review and meta-analysis. Sports Med 49(2), 269–287.',
  url: 'https://doi.org/10.1007/s40279-018-1015-0',
);

const reynerHorne1997 = KnowledgeSource(
  citation:
      'Reyner & Horne (1997): Suppression of sleepiness in drivers: combination of caffeine with a short nap. Psychophysiology 34(6), 721–725.',
  url: 'https://doi.org/10.1111/j.1469-8986.1997.tb02148.x',
);

const reynerHorne1998 = KnowledgeSource(
  citation:
      'Reyner & Horne (1998): Evaluation “in-car” countermeasures to sleepiness: cold air and radio. Sleep 21(1), 46–50.',
  url: 'https://pubmed.ncbi.nlm.nih.gov/9485532/',
);

const shen2006 = KnowledgeSource(
  citation:
      'Shen, Barbera & Shapiro (2006): Distinguishing sleepiness and fatigue: focus on definition and measurement. Sleep Med Rev 10(1), 63–76.',
  url: 'https://doi.org/10.1016/j.smrv.2005.05.004',
);

const gardinerCaffeine2023 = KnowledgeSource(
  citation:
      'Gardiner et al. (2023): The effect of caffeine on subsequent sleep: A systematic review and meta-analysis. Sleep Med Rev 69, 101764.',
  url: 'https://doi.org/10.1016/j.smrv.2023.101764',
);

const gardinerAlcohol2025 = KnowledgeSource(
  citation:
      'Gardiner et al. (2025): The effect of alcohol on subsequent sleep in healthy adults: A systematic review and meta-analysis. Sleep Med Rev 80, 102030.',
  url: 'https://doi.org/10.1016/j.smrv.2024.102030',
);

const vanDerZweerde2019 = KnowledgeSource(
  citation:
      'van der Zweerde et al. (2019): Cognitive behavioral therapy for insomnia: A meta-analysis of long-term effects in controlled studies. Sleep Med Rev 48, 101208.',
  url: 'https://doi.org/10.1016/j.smrv.2019.08.002',
);

const agesCaffeine = KnowledgeSource(
  citation:
      'AGES, Österreichische Agentur für Gesundheit und Ernährungssicherheit: Koffein (Halbwertszeit).',
  url: 'https://www.ages.at/mensch/ernaehrung-lebensmittel/rueckstaende-kontaminanten-von-a-bis-z/koffein',
);

const bfrCaffeine = KnowledgeSource(
  citation:
      'Bundesinstitut für Risikobewertung (BfR): Fragen und Antworten zu Koffein und koffeinhaltigen Lebensmitteln, einschließlich Energy Drinks.',
  url: 'https://www.bfr.bund.de/fragen-und-antworten/thema/fragen-und-antworten-zu-koffein-und-koffeinhaltigen-lebensmitteln-einschliesslich-energy-drinks/',
);

class DiagnosticQuestions {
  static const List<Map<String, dynamic>> questions = [
    // POLITY
    {
      'id': 'pol_1',
      'subject': 'Polity',
      'question': 'Which schedule of the Indian Constitution contains the list of recognized languages?',
      'options': ['Sixth Schedule', 'Seventh Schedule', 'Eighth Schedule', 'Ninth Schedule'],
      'correctIndex': 2,
    },
    {
      'id': 'pol_2',
      'subject': 'Polity',
      'question': 'The concept of "Basic Structure" of the Constitution was propounded in which case?',
      'options': ['Golaknath Case', 'Kesavananda Bharati Case', 'Minerva Mills Case', 'Maneka Gandhi Case'],
      'correctIndex': 1,
    },
    {
      'id': 'pol_3',
      'subject': 'Polity',
      'question': 'Which Article of the Indian Constitution deals with the Right to Constitutional Remedies?',
      'options': ['Article 30', 'Article 32', 'Article 25', 'Article 21'],
      'correctIndex': 1,
    },

    // HISTORY
    {
      'id': 'hist_1',
      'subject': 'History',
      'question': 'The Indus Valley Civilization was discovered in which year?',
      'options': ['1901', '1921', '1935', '1947'],
      'correctIndex': 1,
    },
    {
      'id': 'hist_2',
      'subject': 'History',
      'question': 'Who founded the Maurya Empire?',
      'options': ['Ashoka', 'Bindusara', 'Chandragupta Maurya', 'Chandragupta I'],
      'correctIndex': 2,
    },
    {
      'id': 'hist_3',
      'subject': 'History',
      'question': 'The Battle of Plassey (1757) was fought between the British East India Company and whom?',
      'options': ['Hyder Ali', 'Siraj ud-Daulah', 'Tipu Sultan', 'Mir Qasim'],
      'correctIndex': 1,
    },

    // ECONOMY
    {
      'id': 'econ_1',
      'subject': 'Economy',
      'question': 'Which committee recommended the Goods and Services Tax (GST) in India?',
      'options': ['Kelkar Committee', 'Asim Das Gupta Committee', 'Vijay Kelkar Committee', 'Narasimham Committee'],
      'correctIndex': 1,
    },
    {
      'id': 'econ_2',
      'subject': 'Economy',
      'question': 'What does "Repo Rate" mean in the context of Indian banking?',
      'options': [
        'Rate at which banks lend to each other',
        'Rate at which RBI lends to commercial banks',
        'Rate at which banks pay interest to depositors',
        'Rate at which government borrows from RBI'
      ],
      'correctIndex': 1,
    },
    {
      'id': 'econ_3',
      'subject': 'Economy',
      'question': 'Which Five-Year Plan in India adopted the "Garibi Hatao" slogan?',
      'options': ['Third Plan', 'Fourth Plan', 'Fifth Plan', 'Sixth Plan'],
      'correctIndex': 2,
    },

    // GEOGRAPHY
    {
      'id': 'geo_1',
      'subject': 'Geography',
      'question': 'Which is the longest river in India?',
      'options': ['Godavari', 'Yamuna', 'Ganga', 'Indus'],
      'correctIndex': 2,
    },
    {
      'id': 'geo_2',
      'subject': 'Geography',
      'question': 'The Western Ghats is a biodiverse hotspot running parallel to which coast?',
      'options': ['Northern', 'Eastern', 'Western', 'Southern'],
      'correctIndex': 2,
    },
    {
      'id': 'geo_3',
      'subject': 'Geography',
      'question': 'Which Indian state has the largest area under forest cover?',
      'options': ['Arunachal Pradesh', 'Madhya Pradesh', 'Chhattisgarh', 'Maharashtra'],
      'correctIndex': 0,
    },

    // ENVIRONMENT
    {
      'id': 'env_1',
      'subject': 'Environment',
      'question': 'The Paris Agreement on Climate Change was adopted in which year?',
      'options': ['2012', '2013', '2015', '2016'],
      'correctIndex': 2,
    },
    {
      'id': 'env_2',
      'subject': 'Environment',
      'question': 'Which gas is primarily responsible for the "Greenhouse Effect"?',
      'options': ['Oxygen', 'Nitrogen', 'Carbon Dioxide', 'Ozone'],
      'correctIndex': 2,
    },
    {
      'id': 'env_3',
      'subject': 'Environment',
      'question': 'The Ramsar Convention is related to the conservation of which ecosystem?',
      'options': ['Forests', 'Wetlands', 'Coral Reefs', 'Mangroves'],
      'correctIndex': 1,
    },
  ];

  static List<String> get subjects => ['Polity', 'History', 'Economy', 'Geography', 'Environment'];
}

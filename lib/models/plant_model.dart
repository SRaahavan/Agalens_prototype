class PlantPrediction {
  final String className;
  final double confidence;
  final int index;

  PlantPrediction({
    required this.className,
    required this.confidence,
    required this.index,
  });

  String get displayName {
    final match = RegExp(r'\((.+)\)').firstMatch(className);
    return match != null ? match.group(1)! : className;
  }

  String get scientificName => className.split('(')[0].trim();
  String get confidencePercent => '${(confidence * 100).toStringAsFixed(1)}%';
  double get confidenceValue => confidence * 100;
}

class ScanRecord {
  final String id;
  final String imagePath;
  final PlantPrediction topResult;
  final List<PlantPrediction> allPredictions;
  final DateTime timestamp;

  ScanRecord({
    required this.id,
    required this.imagePath,
    required this.topResult,
    required this.allPredictions,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'topResult': {
          'className': topResult.className,
          'confidence': topResult.confidence,
          'index': topResult.index,
        },
        'timestamp': timestamp.toIso8601String(),
      };

  static ScanRecord fromJson(Map<String, dynamic> json) => ScanRecord(
        id: json['id'],
        imagePath: json['imagePath'],
        topResult: PlantPrediction(
          className: json['topResult']['className'],
          confidence: json['topResult']['confidence'],
          index: json['topResult']['index'],
        ),
        allPredictions: [],
        timestamp: DateTime.parse(json['timestamp']),
      );
}

class PlantInfo {
  final String commonName;
  final String scientificName;
  final String family;
  final String description;
  final List<String> uses;
  final String habitat;
  final String careLevel;
  final String emoji;

  const PlantInfo({
    required this.commonName,
    required this.scientificName,
    required this.family,
    required this.description,
    required this.uses,
    required this.habitat,
    required this.careLevel,
    required this.emoji,
  });
}

// Plant descriptions database
final Map<String, PlantInfo> plantDatabase = {
  'Allium cepa (Onion)': PlantInfo(
    commonName: 'Onion',
    scientificName: 'Allium cepa',
    family: 'Amaryllidaceae',
    description:
        'A widely cultivated vegetable known for its pungent flavor and aroma. Onions have been used in cooking and medicine for thousands of years. They grow underground as bulbs with hollow, blue-green leaves above ground.',
    uses: ['Culinary ingredient', 'Anti-inflammatory', 'Antibacterial', 'Rich in antioxidants', 'Digestive aid'],
    habitat: 'Temperate regions worldwide, prefers well-drained soil',
    careLevel: 'Easy',
    emoji: '🧅',
  ),
  'Aloe barbadensis miller (Aloevera)': PlantInfo(
    commonName: 'Aloe Vera',
    scientificName: 'Aloe barbadensis miller',
    family: 'Asphodelaceae',
    description:
        'A succulent plant species renowned for its medicinal properties. The gel inside its thick, fleshy leaves has been used for centuries to treat burns, skin conditions, and digestive issues. It thrives in arid climates.',
    uses: ['Skin healing & burns', 'Moisturizer', 'Digestive health', 'Hair care', 'Anti-inflammatory'],
    habitat: 'Arid and semi-arid regions, tropical climates',
    careLevel: 'Easy',
    emoji: '🌵',
  ),
  'Azadirachta indica (Neem)': PlantInfo(
    commonName: 'Neem',
    scientificName: 'Azadirachta indica',
    family: 'Meliaceae',
    description:
        'Often called the "village pharmacy" in South Asia, neem is one of the most versatile medicinal trees. Every part of the tree — leaves, bark, seeds, and oil — has therapeutic properties. It has powerful antibacterial, antifungal, and antiviral qualities.',
    uses: ['Natural pesticide', 'Dental care', 'Skin conditions', 'Antifungal', 'Blood purifier'],
    habitat: 'Tropical and subtropical regions, drought-resistant',
    careLevel: 'Easy',
    emoji: '🌿',
  ),
  'Ocimum tenuiflorum (Tulsi)': PlantInfo(
    commonName: 'Holy Basil / Tulsi',
    scientificName: 'Ocimum tenuiflorum',
    family: 'Lamiaceae',
    description:
        'Sacred in Hindu tradition, Tulsi is an aromatic shrub with strong medicinal properties. It is considered an adaptogen, helping the body adapt to stress. It has antimicrobial, anti-inflammatory, and immunomodulatory properties.',
    uses: ['Stress relief (adaptogen)', 'Respiratory health', 'Immune booster', 'Anti-inflammatory', 'Sacred/spiritual use'],
    habitat: 'Tropical and subtropical Asia, gardens worldwide',
    careLevel: 'Easy',
    emoji: '🌱',
  ),
  'Curcuma longa (Turmeric)': PlantInfo(
    commonName: 'Turmeric',
    scientificName: 'Curcuma longa',
    family: 'Zingiberaceae',
    description:
        'A flowering plant whose root is widely used as a spice and in traditional medicine. The active compound curcumin gives turmeric its distinctive yellow color and powerful anti-inflammatory and antioxidant properties.',
    uses: ['Anti-inflammatory', 'Antioxidant', 'Culinary spice', 'Joint health', 'Digestive health'],
    habitat: 'Tropical South and Southeast Asia',
    careLevel: 'Moderate',
    emoji: '🟡',
  ),
  'Mentha (Mint)': PlantInfo(
    commonName: 'Mint',
    scientificName: 'Mentha spp.',
    family: 'Lamiaceae',
    description:
        'A fragrant herb with a refreshing cool sensation due to menthol. Mint grows vigorously and spreads quickly. It has been used medicinally for thousands of years for digestion, headaches, and respiratory issues.',
    uses: ['Digestive aid', 'Headache relief', 'Culinary herb', 'Oral hygiene', 'Aromatherapy'],
    habitat: 'Moist habitats, temperate regions worldwide',
    careLevel: 'Easy',
    emoji: '🌿',
  ),
  'Carica papaya (Papaya)': PlantInfo(
    commonName: 'Papaya',
    scientificName: 'Carica papaya',
    family: 'Caricaceae',
    description:
        'A tropical fruit tree with large, melon-like fruits. The enzyme papain found in papaya aids digestion and has anti-inflammatory properties. Both the fruit and leaves have medicinal uses, including treatment of dengue fever.',
    uses: ['Digestive enzyme (papain)', 'Dengue fever treatment', 'Skin brightening', 'Anti-parasitic', 'Rich in vitamins A & C'],
    habitat: 'Tropical and subtropical regions',
    careLevel: 'Moderate',
    emoji: '🍈',
  ),
  'Hibiscus rosa-sinensis (Hibiscus)': PlantInfo(
    commonName: 'Hibiscus',
    scientificName: 'Hibiscus rosa-sinensis',
    family: 'Malvaceae',
    description:
        'A large flowering shrub known for its stunning trumpet-shaped flowers in brilliant red, pink, yellow, and white. Beyond ornamental use, hibiscus has significant medicinal value, especially for heart health and hair care.',
    uses: ['Heart health', 'Blood pressure reduction', 'Hair growth', 'Herbal tea', 'Antioxidant-rich'],
    habitat: 'Tropical and subtropical Asia, widely cultivated',
    careLevel: 'Moderate',
    emoji: '🌺',
  ),
  'Moringa oleifera (Moringa_Drumstick)': PlantInfo(
    commonName: 'Moringa / Drumstick Tree',
    scientificName: 'Moringa oleifera',
    family: 'Moringaceae',
    description:
        'Known as the "miracle tree" or "tree of life," moringa is exceptionally nutritious. Its leaves contain more nutrients per gram than most other plants. It is used to combat malnutrition and has potent anti-inflammatory and antioxidant properties.',
    uses: ['Highly nutritious superfood', 'Anti-inflammatory', 'Blood sugar regulation', 'Antioxidant', 'Water purification'],
    habitat: 'Sub-Himalayan regions, tropical and subtropical areas',
    careLevel: 'Easy',
    emoji: '🌳',
  ),
  'Rosa rubiginosa (Rose)': PlantInfo(
    commonName: 'Rose',
    scientificName: 'Rosa rubiginosa',
    family: 'Rosaceae',
    description:
        'One of the most beloved flowering plants in the world. Roses have been cultivated for millennia for their beauty and fragrance. Rose petals and rosehips are used in cooking, cosmetics, and traditional medicine.',
    uses: ['Aromatherapy', 'Skin care (rose water)', 'Vitamin C (rosehips)', 'Anti-anxiety', 'Culinary uses'],
    habitat: 'Temperate regions worldwide',
    careLevel: 'Moderate',
    emoji: '🌹',
  ),
  'Zingiber officinale (Ginger)': PlantInfo(
    commonName: 'Ginger',
    scientificName: 'Zingiber officinale',
    family: 'Zingiberaceae',
    description:
        'A flowering plant whose rhizome (root) is widely used as a spice and folk medicine. Ginger has a warm, spicy aroma and flavor. It is one of the most extensively used medicinal plants globally for nausea, digestion, and inflammation.',
    uses: ['Nausea relief', 'Anti-inflammatory', 'Digestive aid', 'Cold & flu remedy', 'Culinary spice'],
    habitat: 'Tropical Asia, widely cultivated worldwide',
    careLevel: 'Moderate',
    emoji: '🫚',
  ),
  'Citrus limon (Lemon)': PlantInfo(
    commonName: 'Lemon',
    scientificName: 'Citrus limon',
    family: 'Rutaceae',
    description:
        'A small evergreen tree producing yellow, oval citrus fruits. Rich in vitamin C and antioxidants, lemon has numerous culinary and medicinal applications. Its juice, peel, and essential oil are all used therapeutically.',
    uses: ['Vitamin C source', 'Immune booster', 'Digestive aid', 'Skin brightening', 'Antibacterial'],
    habitat: 'Mediterranean climate, tropical and subtropical regions',
    careLevel: 'Moderate',
    emoji: '🍋',
  ),
  'Mangifera indica (Mango)': PlantInfo(
    commonName: 'Mango',
    scientificName: 'Mangifera indica',
    family: 'Anacardiaceae',
    description:
        'Known as the "king of fruits," mango is a tropical fruit tree native to South Asia. Rich in vitamins, minerals, and antioxidants, both the fruit and other parts of the tree have medicinal uses in Ayurveda and folk medicine.',
    uses: ['Rich in vitamins A & C', 'Digestive health', 'Antioxidant', 'Blood sugar regulation', 'Immune support'],
    habitat: 'Tropical and subtropical South and Southeast Asia',
    careLevel: 'Moderate',
    emoji: '🥭',
  ),
  'Coriandrum sativum (Coriander)': PlantInfo(
    commonName: 'Coriander / Cilantro',
    scientificName: 'Coriandrum sativum',
    family: 'Apiaceae',
    description:
        'An annual herb used extensively in culinary and medicinal applications worldwide. All parts of the plant are edible. The leaves (cilantro) and dried seeds (coriander) have distinctly different flavors. Rich in antioxidants and has antimicrobial properties.',
    uses: ['Culinary herb & spice', 'Digestive aid', 'Anti-anxiety', 'Blood sugar control', 'Heavy metal detox'],
    habitat: 'Mediterranean and Middle Eastern regions, widely cultivated',
    careLevel: 'Easy',
    emoji: '🌿',
  ),
  'Psidium guajava (Guava)': PlantInfo(
    commonName: 'Guava',
    scientificName: 'Psidium guajava',
    family: 'Myrtaceae',
    description:
        'A tropical fruit tree with exceptional nutritional value. Guava contains more vitamin C than oranges and is packed with antioxidants. The leaves are also widely used medicinally for diarrhea, diabetes, and wound healing.',
    uses: ['High vitamin C content', 'Diarrhea treatment', 'Blood sugar control', 'Wound healing', 'Antioxidant-rich'],
    habitat: 'Tropical and subtropical regions worldwide',
    careLevel: 'Easy',
    emoji: '🍈',
  ),
  'Tagetes (Marigold)': PlantInfo(
    commonName: 'Marigold',
    scientificName: 'Tagetes spp.',
    family: 'Asteraceae',
    description:
        'Bright, cheerful flowering plants known for their vivid orange and yellow blooms. Beyond their ornamental value, marigolds have significant medicinal properties. They are used in skin care, eye health, and as natural pest repellents in gardens.',
    uses: ['Skin healing', 'Anti-inflammatory', 'Eye health (lutein)', 'Natural pesticide', 'Wound care'],
    habitat: 'Americas, widely cultivated worldwide',
    careLevel: 'Easy',
    emoji: '🌼',
  ),
  'Bambusa vulgaris (Bamboo)': PlantInfo(
    commonName: 'Bamboo',
    scientificName: 'Bambusa vulgaris',
    family: 'Poaceae',
    description:
        'One of the fastest-growing plants on Earth, bamboo is incredibly versatile. Used for construction, food, and medicine, bamboo shoots are nutritious and the plant itself has significant environmental benefits as a carbon sink.',
    uses: ['Construction material', 'Edible shoots', 'Anti-inflammatory', 'Silica source', 'Environmental restoration'],
    habitat: 'Tropical and subtropical Asia and Americas',
    careLevel: 'Easy',
    emoji: '🎍',
  ),
  'Ficus Religiosa (Peepal Tree)': PlantInfo(
    commonName: 'Sacred Fig / Peepal Tree',
    scientificName: 'Ficus religiosa',
    family: 'Moraceae',
    description:
        'A sacred tree in Hinduism, Buddhism, and Jainism. The Peepal tree is revered as the tree under which Gautama Buddha attained enlightenment. It is also one of the longest-living trees and has significant medicinal properties.',
    uses: ['Sacred/spiritual significance', 'Wound healing', 'Skin disorders', 'Asthma treatment', 'Antifungal'],
    habitat: 'Indian subcontinent, Southeast Asia',
    careLevel: 'Easy',
    emoji: '🌳',
  ),
  'Ocimum basilicum (kamakasturi)': PlantInfo(
    commonName: 'Basil',
    scientificName: 'Ocimum basilicum',
    family: 'Lamiaceae',
    description:
        'A culinary and medicinal herb with a sweet, clove-like fragrance. Basil is rich in essential oils, vitamins, and minerals. It has anti-inflammatory, antibacterial, and adaptogenic properties.',
    uses: ['Culinary herb', 'Stress relief', 'Anti-inflammatory', 'Antibacterial', 'Digestive health'],
    habitat: 'Tropical and subtropical Asia, widely cultivated',
    careLevel: 'Easy',
    emoji: '🌿',
  ),
  'Tamarindus indica (Tamarind)': PlantInfo(
    commonName: 'Tamarind',
    scientificName: 'Tamarindus indica',
    family: 'Fabaceae',
    description:
        'A tropical tree producing sour, edible pod-like fruits. Tamarind is rich in tartaric acid, giving it its characteristic sour taste. It has been used in traditional medicine for digestive issues, fever, and as a laxative.',
    uses: ['Digestive laxative', 'Fever reduction', 'Culinary ingredient', 'Rich in B vitamins', 'Antioxidant'],
    habitat: 'Sub-Saharan Africa, tropical regions worldwide',
    careLevel: 'Easy',
    emoji: '🌰',
  ),
};

PlantInfo getPlantInfo(String className) {
  if (plantDatabase.containsKey(className)) {
    return plantDatabase[className]!;
  }
  // Generate generic info for plants not in database
  final displayName = className.contains('(')
      ? className.split('(')[1].replaceAll(')', '')
      : className;
  final scientific = className.split('(')[0].trim();
  return PlantInfo(
    commonName: displayName,
    scientificName: scientific,
    family: 'Plantae',
    description:
        '$displayName is a plant species with traditional medicinal and cultural significance. It has been used in various indigenous and Ayurvedic medicine systems. This plant may have various beneficial properties including antimicrobial, anti-inflammatory, and nutritional qualities.',
    uses: ['Traditional medicine', 'Culinary uses', 'Medicinal properties', 'Cultural significance'],
    habitat: 'Tropical and subtropical regions of South Asia',
    careLevel: 'Moderate',
    emoji: '🌿',
  );
}

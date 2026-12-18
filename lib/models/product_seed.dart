import 'product.dart';

/// Фото флаконов (Unsplash, бесплатная лицензия). Если сети нет —
/// ProductImage покажет нарисованный флакон из assets/products/.
const Map<String, String> seedPhotos = {
  'seed_1':
      'https://images.unsplash.com/photo-1594035910387-fea47794261f?auto=format&fit=crop&w=600&q=80',
  'seed_2':
      'https://images.unsplash.com/photo-1458538977777-0549b2370168?auto=format&fit=crop&w=600&q=80',
  'seed_3':
      'https://images.unsplash.com/photo-1588514912908-8f5891714f8d?auto=format&fit=crop&w=600&q=80',
  'seed_4':
      'https://images.unsplash.com/photo-1541643600914-78b084683601?auto=format&fit=crop&w=600&q=80',
  'seed_5':
      'https://images.unsplash.com/photo-1610461888750-10bfc601b874?auto=format&fit=crop&w=600&q=80',
  'seed_6':
      'https://images.unsplash.com/photo-1587017539504-67cfbddac569?auto=format&fit=crop&w=600&q=80',
  'seed_7':
      'https://images.unsplash.com/photo-1547887537-6158d64c35b3?auto=format&fit=crop&w=600&q=80',
  'seed_8':
      'https://images.unsplash.com/photo-1590736704728-f4730bb30770?auto=format&fit=crop&w=600&q=80',
  'seed_9':
      'https://images.unsplash.com/photo-1763986665850-6e66549aa8e0?auto=format&fit=crop&w=600&q=80',
  'seed_10':
      'https://images.unsplash.com/photo-1523293182086-7651a899d37f?auto=format&fit=crop&w=600&q=80',
};

List<Product> buildSeedProducts() => const [
      Product(
        id: 'seed_1',
        imageUrl:
            'https://images.unsplash.com/photo-1594035910387-fea47794261f?auto=format&fit=crop&w=600&q=80',
        title: 'Tom Ford Oud Wood',
        category: 'Eau de Parfum',
        price: 89990,
        rating: 4.9,
        description:
            'A rare, exotic, and distinctive fragrance featuring classic woods and the iconic Tom Ford oud. Features rich notes of rose wood and cardamom.',
      ),
      Product(
        id: 'seed_2',
        imageUrl:
            'https://images.unsplash.com/photo-1458538977777-0549b2370168?auto=format&fit=crop&w=600&q=80',
        title: 'Baccarat Rouge 540',
        category: 'Extrait de Parfum',
        price: 96990,
        rating: 4.8,
        description:
            'Luminous and sophisticated, Baccarat Rouge 540 lays on the skin like an amber floral and woody breeze.',
      ),
      Product(
        id: 'seed_3',
        imageUrl:
            'https://images.unsplash.com/photo-1588514912908-8f5891714f8d?auto=format&fit=crop&w=600&q=80',
        title: 'Creed Aventus',
        category: 'Eau de Parfum',
        price: 84990,
        rating: 4.7,
        description:
            'Sensual, audacious and contemporary, this rich and iconic Eau de Parfum combines tantalizing fruity head notes with a woody base.',
      ),
      Product(
        id: 'seed_4',
        imageUrl:
            'https://images.unsplash.com/photo-1541643600914-78b084683601?auto=format&fit=crop&w=600&q=80',
        title: 'Chanel Coco Mademoiselle',
        category: 'Eau de Parfum',
        price: 54990,
        rating: 4.6,
        description:
            'An oriental, fresh and sensual fragrance with notes of orange, jasmine, rose and patchouli.',
      ),
      Product(
        id: 'seed_5',
        imageUrl:
            'https://images.unsplash.com/photo-1610461888750-10bfc601b874?auto=format&fit=crop&w=600&q=80',
        title: 'YSL Black Opium',
        category: 'Eau de Parfum',
        price: 49990,
        rating: 4.5,
        description:
            'An addictive gourmand floral with black coffee, white flowers and a sweet vanilla trail.',
      ),
      Product(
        id: 'seed_6',
        imageUrl:
            'https://images.unsplash.com/photo-1587017539504-67cfbddac569?auto=format&fit=crop&w=600&q=80',
        title: "Hermès Terre d'Hermès",
        category: 'Eau de Toilette',
        price: 44990,
        rating: 4.6,
        description:
            'A mineral woody fragrance built around orange, flint and vetiver. Earthy, bold and timeless.',
      ),
      Product(
        id: 'seed_7',
        imageUrl:
            'https://images.unsplash.com/photo-1547887537-6158d64c35b3?auto=format&fit=crop&w=600&q=80',
        title: 'MFK Grand Soir',
        category: 'Eau de Parfum',
        price: 79990,
        rating: 4.7,
        description:
            'A warm amber evening fragrance with benzoin, labdanum and tonka bean.',
      ),
      Product(
        id: 'seed_8',
        imageUrl:
            'https://images.unsplash.com/photo-1590736704728-f4730bb30770?auto=format&fit=crop&w=600&q=80',
        title: 'Guerlain Shalimar',
        category: 'Parfum',
        price: 64990,
        rating: 4.4,
        description:
            'The legendary oriental: bergamot, iris, vanilla and a smoky, sensual dry-down.',
      ),
      Product(
        id: 'seed_9',
        imageUrl:
            'https://images.unsplash.com/photo-1763986665850-6e66549aa8e0?auto=format&fit=crop&w=600&q=80',
        title: "Dior J'adore",
        category: 'Eau de Parfum',
        price: 52990,
        rating: 4.5,
        description:
            'A luminous floral bouquet of ylang-ylang, damascus rose and jasmine.',
      ),
      Product(
        id: 'seed_10',
        imageUrl:
            'https://images.unsplash.com/photo-1523293182086-7651a899d37f?auto=format&fit=crop&w=600&q=80',
        title: 'Armani Acqua di Giò Profumo',
        category: 'Parfum',
        price: 46990,
        rating: 4.6,
        description:
            'A deep aquatic fragrance with marine notes, incense and patchouli.',
      ),
    ];

class ProductFactory {
  static int _counter = 0;

  static const List<List<String>> _templates = [
    ['Dior Sauvage Elixir', 'Extrait de Parfum', '87990', '4.8', 'A concentrated woody-spicy elixir with cinnamon, nutmeg and licorice.'],
    ['Bleu de Chanel', 'Eau de Parfum', '71990', '4.7', 'A fresh, woody aromatic scent with citrus, incense and cedar.'],
    ['YSL Libre', 'Eau de Parfum', '64990', '4.5', 'A bold floral with lavender, orange blossom and warm vanilla.'],
    ['Byredo Gypsy Water', 'Eau de Parfum', '105990', '4.6', 'A woody, airy fragrance with pine needles, incense and sandalwood.'],
    ['Le Labo Santal 33', 'Eau de Parfum', '99990', '4.7', 'An iconic smoky sandalwood with leather and cedar.'],
    ['Jo Malone Wood Sage & Sea Salt', 'Cologne', '48990', '4.4', 'Windswept shores: ambrette seeds, sea salt and sage.'],
    ['Xerjoff Naxos', 'Eau de Parfum', '129990', '4.9', 'Honey, tobacco, lavender and vanilla in a rich Sicilian blend.'],
    ['Maison Margiela Replica Jazz Club', 'Eau de Toilette', '59990', '4.6', 'Rum, tobacco leaf and vanilla — a smoky night in a jazz bar.'],
  ];

  static Product generate() {
    final t = _templates[_counter % _templates.length];
    _counter++;
    return Product(
      id: 'new_${DateTime.now().microsecondsSinceEpoch}',
      title: t[0],
      category: t[1],
      price: double.parse(t[2]), // цена в тенге
      rating: double.parse(t[3]),
      description: t[4],
      imageUrl: '', // фото подставит ProductImage (запасное)
      isNew: true,
    );
  }
}

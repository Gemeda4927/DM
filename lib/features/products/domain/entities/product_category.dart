enum ProductCategory {
  hair('Hair & Wigs'),
  braids('Braids'),
  hairCare('Hair Care'),
  makeup('Makeup'),
  skinCare('Skin Care'),
  nailsFragrance('Nails & Scent');

  const ProductCategory(this.label);

  final String label;

  static ProductCategory fromKey(String key) =>
      ProductCategory.values.firstWhere((c) => c.name == key);
}

enum PaymentMethod {
  cashOnDelivery('Cash on delivery', 'Pay in cash when your order arrives'),
  telebirr('telebirr', 'Pay from your telebirr wallet'),
  cbeBirr('CBE Birr', 'Pay with Commercial Bank of Ethiopia');

  const PaymentMethod(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

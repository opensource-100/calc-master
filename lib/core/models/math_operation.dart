enum MathOperation {
  add('加法', '+'),
  subtract('减法', '-'),
  multiply('乘法', '×'),
  divide('除法', '÷');

  const MathOperation(this.label, this.symbol);

  final String label;
  final String symbol;
}

/// xorshift32: yalnız kaydırma ve XOR kullandığı için VM ve web'de aynı diziyi üretir.
class XorShift32 {
  XorShift32(int seed) : _s = (seed & 0xFFFFFFFF) == 0 ? 0x9E3779B9 : (seed & 0xFFFFFFFF);

  int _s;

  int nextUint32() {
    var x = _s;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    _s = x & 0xFFFFFFFF;
    return _s;
  }

  /// [0, 1) aralığında sayı.
  double nextDouble() => nextUint32() / 4294967296.0;
}

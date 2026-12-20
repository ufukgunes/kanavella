/// [v] değerini [a] ile [b] arasına sıkıştırır; sınırların sırası önemsizdir.
///
/// `double.clamp` alt sınır üst sınırdan büyükse hata fırlatır. Ekran hesaplarında
/// iki sınır kayan nokta yuvarlamasıyla birkaç ulp yer değiştirebilir (kırpma
/// çerçevesi görsele tam eşitken); bu durumda iki sınırın ortası döner.
double clampSpan(double v, double a, double b) {
  if (a <= b) return v < a ? a : (v > b ? b : v);
  return (a + b) / 2;
}

# Upute za dnevne kartice

Svako jutro, nakon izdanja Novina, dnevni zadatak napravi **10 novih kartica za učenje**.
InkApp "Kartice" ih preuzima i ponavlja metodom razmaknutog ponavljanja (Leitner).

## Raspodjela (10 kartica)

| kategorija (`kat`) | broj | sadržaj |
|---|---|---|
| `jezik` | 4 | **španjolski, početnik (A1–A2)** |
| `ai` | 2 | AI i tehnologija: pojmovi i koncepti (modeli, tokeni, sigurnost, programiranje, hardver) |
| `znanje` | 2 | opće znanje: povijest, znanost, geografija, ekonomija |
| `vijesti` | 2 | činjenice ili pojmovi iz **današnjeg izdanja Novina** (`izdanja/<datum>.json`) |

## Pravila

- **Prednja strana** (`prednja`): kratko pitanje ili izraz, najviše ~80 znakova.
- **Odgovor** (`odgovor`): jasan i kratak, 1–2 rečenice, najviše ~200 znakova.
- **Primjer** (`primjer`, neobavezno): za jezik uvijek kratka rečenica na španjolskom
  s prijevodom ("Quiero un café. – Želim kavu."); za ostalo samo ako pomaže.
- Piši na hrvatskom (osim španjolskih riječi). Samo provjerljive činjenice; ako nisi
  siguran, uzmi drugu temu.
- **Bez ponavljanja:** prije pisanja pogledaj `kartice/izvor/*.json` i ne ponavljaj kartice
  (ni istu činjenicu drugim riječima).
- Kartice iz vijesti neka budu ono što vrijedi zapamtiti (tko, što, koliko), a ne sitnice.
  Isti filteri kao za Novine: bez MasterChefa, lifestylea, sport samo ako je od šireg značaja.

## Španjolski: plan za početnika

- Radi temu po temu redom, otprilike jedan tjedan po temi (28 kartica). Koju si temu
  obradio vidi se iz prijašnjih kartica (polje `tema`).
- Od 4 jezične kartice dnevno: **3 nove** (španjolski → hrvatski) i **1 obrnuta**
  (hrvatski → španjolski) za riječ iz prijašnjih dana.
- Imenice uvijek s članom (`el pan`, `la casa`). Kod nepravilnog izgovora dodaj kratak
  naputak u uglatim zagradama, npr. `la ciudad [la sjudad]`.

Teme redom:
1. pozdravi i predstavljanje
2. brojevi 1–20
3. dani, mjeseci, godišnja doba
4. obitelj
5. hrana i piće
6. u kafiću i restoranu
7. boje i opisi (velik, mali, lijep…)
8. grad i snalaženje (gdje je…, lijevo, desno)
9. prijevoz i putovanje
10. kupovina i cijene, brojevi do 100
11. vrijeme (sat) i dnevna rutina
12. vremenske prilike
13. tijelo i zdravlje
14. posao i ured
15. osnovni glagoli: ser, estar, tener, ir, querer, poder (sadašnje vrijeme)
16. kuća i stan
17. slobodno vrijeme i hobiji
18. ponavljanje i najčešće fraze

Nakon teme 18 kreni na razinu A2 (prošlo vrijeme, česti izrazi), istim redom.

## Postupak

1. Napiši `kartice/izvor/<datum>.json`:

```json
{
  "datum": "2026-11-30",
  "kartice": [
    {"kat": "jezik", "tema": "pozdravi i predstavljanje", "prednja": "¡Hola!", "odgovor": "Bok! / Zdravo!", "primjer": "¡Hola! ¿Qué tal? – Bok! Kako si?"},
    {"kat": "ai", "prednja": "Što je token kod jezičnih modela?", "odgovor": "…"}
  ]
}
```

2. `python3 napravi_kartice.py` – provjeri datoteke i složi `kartice.txt` (kartice iz
   zadnjih 30 dana) koji aplikacija preuzima.

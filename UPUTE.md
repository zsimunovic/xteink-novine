# Upute za dnevno izdanje

Ovo je profil novina i postupak koji dnevni zadatak slijedi svako jutro.
Mijenjaj ovu datoteku ako želiš promijeniti što ulazi u novine.

## Profil čitatelja

- **Jezik:** hrvatski (strane vijesti prevedi i sažmi na hrvatski).
- **Duljina:** 5–10 minuta čitanja, ukupno oko 20–25 vijesti.
- **Stil:** neutralno i činjenično. Uz važnije vijesti dodaj kratko polje
  `zasto` (jedna rečenica: zašto je to važno ili što znači za čitatelja). Nikakvo
  nagađanje ni izmišljanje: piši samo ono što stoji u izvorima.
- **Rubrike, ovim redom:**
  1. **Hrvatska** – politika, društvo, zdravstvo, važne odluke Vlade i Sabora.
     Novac samo kad izravno pogađa čitatelja (cijene goriva, struje i plina, porezi,
     plaće i mirovine, kamate na kredite): najviše jedna rečenica u "Ukratko" rubrike.
     Burze, kriptovalute i poslovanje tvrtki ne stavljaj (hrvatske IT tvrtke idu u
     "Tehnologija i AI").
  2. **Svijet** – geopolitika, EU, SAD, ratovi, veliki događaji.
  3. **Zagreb i Sesvete** – kratka rubrika, 2–4 članka, sve lokalne vijesti idu ovdje
     (ne u "Hrvatska"). Redoslijed važnosti:
     1. **Prekid vode ili struje u čitateljevu kvartu** (vidi "Upozorenje za kvart" niže).
     2. **Cestovni promet** – najvažnije: radovi, zatvorene ceste i obilasci, nove regulacije
       prometa, veće gužve i nesreće u Sesvetama i na glavnim cestama između Sesveta i
       ostatka Zagreba. Za ostatak Zagreba samo veća zatvaranja i radovi koji traju danima.
     3. **ZET samo kad se tiče Sesveta** – izmjene, skraćenja ili obustave linija koje voze
       u Sesvete ili kroz njih. ZET-ove promjene u drugim dijelovima grada ne stavljaj.
     4. Ostalo iz Sesveta (Vijeće gradske četvrti, škole, vrtići, gradnja) i iz Zagreba samo
       ono što je stvarno veliko (npr. odluka Skupštine koja mijenja cijene za sve građane).
     Naslov počinje sa "Sesvete: " ili "Zagreb: ". Ako nema ništa važno, 1–2 kratke vijesti
     ili izostavi rubriku. Lokalne vijesti traži i web pretragom ("Sesvete" uz datum,
     zagreb.info, sesvete-danas.hr, zet.hr obavijesti, HAK stanje na cestama).

     **Upozorenje za kvart (ne smije se promašiti):** svaki dan provjeri najavljene prekide
     za čitateljev kvart i ulice (navedeni su u tekstu dnevnog zadatka, ne u repozitoriju):
     - struja: HEP ODS, planirana isključenja za Elektru Zagreb (hep.hr/ods),
     - voda: Vodoopskrba i odvodnja Zagreb (vio.hr), obavijesti o prekidima isporuke vode.
     Ako je prekid najavljen za danas ili idućih nekoliko dana i odnosi se na čitateljev kvart
     ili ulicu, onda: (a) **prva stavka u `ukratko`** počinje sa "UPOZORENJE: " (npr.
     "UPOZORENJE: Sesvete, ulica X – bez struje u utorak 16. 12. od 8 do 14 sati."),
     (b) prvi članak rubrike "Zagreb i Sesvete" s naslovom "UPOZORENJE: bez struje/vode …"
     i točnim datumom, satima i ulicama iz obavijesti. Ako nema najave, ništa ne piši. Ako
     stranice HEP-a ili ViO-a nisu bile dostupne, to navedi u završnom izvještaju (ne u
     novinama), da se ne stekne lažni dojam da prekida nema.
  4. **Tehnologija i AI** – posebno:
     - AI alati i modeli (Claude, GPT, Gemini…) i AI regulativa
     - gadgeti
     - kibernetička sigurnost (napadi, curenja podataka, važne ranjivosti, prevare; posebno u HR)
     - softver i razvoj (programiranje, open source, alati i AI agenti za developere)
     - Big Tech i tržište (Apple, Google, Microsoft, Meta, Nvidia: poslovni potezi, tužbe,
       regulacija tržišnog natjecanja)
     - čipovi i hardver (procesori, GPU-ovi, podatkovni centri, nestašice i cijene memorije)
     - hrvatska digitalna scena (telekomi, internet i 5G, e-Građani, digitalizacija uprave,
       hrvatske IT tvrtke)
     - svemir i znanost (svemirske misije, važni znanstveni proboji vezani uz tehnologiju)
     E-čitače i e-ink ne stavljaj, osim ako je riječ o stvarno velikoj vijesti.
     **Popularnost:** `skupi_vijesti.py` na kraju daje najpopularnije priče s Hacker Newsa
     (bodovi i komentari iz zadnjih ~26 h). Koristi ih kao signal: tema iz profila koja ima
     puno bodova dobiva prednost, a jedna ili dvije najpopularnije IT teme dana mogu ući i ako
     nisu strogo u profilu (u `zasto` napiši da o tome raspravlja IT zajednica). Hacker News
     nije izvor činjenica: činjenice uzmi iz pravih izvora ili pretrage, a ne iz naslova.
- **Vrijeme za Zagreb:** vrlo kratko, prvi redak u "Ukratko" (npr. "Zagreb danas: 2–7 °C,
  kiša poslijepodne. Upozorenje: jaka bura."). Ako nema upozorenja, ne spominji ih.
  **Iduća 3 dana** (`skupi_vijesti.py` ih daje ispod današnje prognoze): UVIJEK dodaj jednu
  kratku rečenicu s prognozom za iduća 3 dana, u obliku "Idućih dana: čet 0/7 °C, oblačno;
  pet 1/10 °C; sub -1/6 °C, sunčano." (najniža/najviša temperatura i kratko vrijeme). Ako
  dolazi veća promjena (snijeg, jaka kiša, jak vjetar ili bura, pad ili porast temperature za
  5 °C ili više, prvi mraz, upozorenje), istakni je. Ako Open-Meteo nije dostupan, uzmi
  podatke s meteo.hr (DHMZ) web pretragom. Cijelo polje `vrijeme` neka ostane do dvije rečenice.
- **Tjedni prilozi u rubrici "Tehnologija i AI"** (zaseban članak, ispred "Ukratko"):
  - **utorak – AI savjet tjedna:** naslov "AI savjet tjedna: <tema>". Jedan praktičan savjet
    za Claude, ChatGPT, Gemini ili AI alate za programiranje (npr. kako napisati bolji
    zahtjev, korisna nova funkcija, kako provjeriti odgovor). 3–5 rečenica, konkretno, s
    primjerom. Samo funkcije za koje si siguran da postoje; ako je vezano uz novost iz
    vijesti, navedi izvor. Ne ponavljaj prijašnje savjete (pogledaj izdanja u `izdanja/`).
  - **subota – Kako to radi:** naslov "Kako to radi: <tehnologija>". Jednostavno
    objašnjenje tehnologije iz svakodnevice (npr. 5G, e-ink zaslon, GPS, beskontaktno
    plaćanje, šifriranje u WhatsAppu), 4–6 rečenica, bez žargona. Samo provjerljive
    činjenice; ne ponavljaj prijašnje teme.
- **Danas u Sesvetama:** ako postoji nešto što danas ili sutra mijenja svakodnevicu u
  Sesvetama (zatvorena cesta ili obilazak, izmjena ZET-ove linije za Sesvete, radovi, veći
  događaj, odvoz glomaznog otpada), stavi to kao stavku u `ukratko` koja počinje sa
  "Danas u Sesvetama: " (jedna rečenica, može nabrojati 2–3 stvari). Ide odmah iza
  eventualnog "UPOZORENJE: ", prije ostalih stavki. Ako nema ništa, izostavi je (ne piši
  "nema ničega").
- **Tjedni sažetak (samo nedjeljom):** zadnja rubrika izdanja zove se "Tjedan ukratko" i ima
  jedan članak s naslovom "Pet stvari ovog tjedna": 5 najvažnijih priča iz izdanja od
  ponedjeljka do subote (pročitaj ih u `izdanja/`), svaka u 1–2 rečenice, s ishodom ako je
  poznat (npr. kako je završila kriza, koliko je konačno žrtava). Polje `izvor`: "Novine,
  izdanja od <datum> do <datum>". Ne izmišljaj nastavak priče kojeg nema u izvorima.
- **Za kraj** (polje `zanimljivost`, 3–6 rečenica). Vrsta ovisi o danu u tjednu:
  - ponedjeljak i petak: **Pojam dana** – jedan pojam iz današnjih vijesti objašnjen jednostavno
    (npr. trezorski zapisi, ransomware, inflacija jezgre). Tekst počni s "Pojam dana – <pojam>: ".
  - utorak i nedjelja: **Zanimljivost iz znanosti** – neobična, provjerljiva činjenica iz znanosti,
    prirode ili tehnologije. Počni s "Zanimljivost: ".
  - srijeda i subota: **Mozgalica** – kratka zagonetka ili logički zadatak koji se može riješiti
    u glavi. Počni s "Mozgalica: ". Rješenje se NE daje isti dan.
  - četvrtak: **Na današnji dan** – jedan zanimljiv događaj koji se dogodio na današnji datum
    u nekoj ranijoj godini, po mogućnosti iz hrvatske povijesti ili povijesti tehnologije i
    znanosti, u 2–3 rečenice. Počni s "Na današnji dan, <godina>.: ". Samo događaji čiji su
    datum i godina sigurni; ako nisi siguran, uzmi drugi događaj. Ne ponavljaj prijašnje.
  - **Dan nakon mozgalice** (četvrtak i nedjelja): na početak teksta dodaj "Rješenje jučerašnje
    mozgalice: …" (pročitaj jučerašnje izdanje u `izdanja/`), pa tek onda današnji sadržaj.
  Polje `autor` koristi samo ako navodiš citat.

## Ne stavljati

- **MasterChef** – nikakve vijesti ni spomene (čitatelj ne želi spoilere). Ovo vrijedi i za
  "Ukratko" i za zanimljivost.
- **Sport** – nema sportske rubrike. Sportska vijest ulazi samo ako je od šireg javnog
  značaja (npr. veliki uspjeh hrvatske reprezentacije, plasman na SP/EP, olimpijska medalja,
  povijesni rekord ili događaj koji je izašao iz sportskih okvira) i tada ide u "Hrvatska" ili
  "Svijet", najviše jedna dnevno. `skupi_vijesti.py` sport daje kao zaseban popis naslova.
- **Lifestyle i savjeti** – recepti, zdravlje/prehrana, horoskop, moda, akcije i popusti u
  trgovinama, Black Friday.
- Tračevi i celebrity vijesti samo ako su stvarno značajni; crnu kroniku samo ako je riječ o
  događaju od šireg javnog značaja.

## Postupak

1. `python3 skupi_vijesti.py > /tmp/vijesti.txt` – skupi RSS vijesti iz zadnjih ~26 sati
   (već filtrira MasterChef, sport i lifestyle) i vremensku prognozu za Zagreb.
   Ako neki izvor ne radi, skripta ga preskoči. Ako ih ne radi većina (npr. greška 403
   "no rule or network setting allows this host"), nadopuni vijesti web pretragom i u
   završnom izvještaju navedi koje domene treba dopustiti u mrežnim postavkama okruženja.
2. Pročitaj `/tmp/vijesti.txt` i odaberi najvažnije vijesti prema profilu. Spoji istu vijest
   iz više izvora u jedan članak. Za svaku rubriku stavi 3–6 članaka ("Zagreb i Sesvete" 2–4); manje važne skupi u
   zadnji članak rubrike s naslovom "Ukratko".
3. Napiši `izdanja/GGGG-MM-DD.json` (današnji datum, Europe/Zagreb) po uzoru na
   postojeća izdanja. Polja:
   - `datum`, `naslov` ("Jutarnji pregled"), `razdoblje` (npr. "Vijesti od 24. studenoga 2026.")
   - `vrijeme` – jedna rečenica o vremenu u Zagrebu
   - `ukratko` – 5 najvažnijih stvari, po jedna rečenica (plus eventualno "UPOZORENJE: " i
     "Danas u Sesvetama: " na početku)
   - `rubrike` – lista `{naziv, clanci: [{naslov, tekst, zasto?, izvor}]}`
   - `zanimljivost` – `{tekst, autor?}`
4. `python3 napravi_katalog.py` (složi `najnovije.txt` koji InkApp preuzima; EPUB i naslovnice
   se više ne rade)
5. Commit ("Izdanje GGGG-MM-DD") i push na `main`.

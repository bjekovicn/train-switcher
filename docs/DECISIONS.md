# Odluke – Train Switcher: Rail Rush (ranije Switchman / Skretničar)

Ovo je jedini važeći spisak dogovorenih odluka (prenesen iz web prototipa). Kad se razlikuje od starog koncepta, važi ovaj fajl.

## Opšte
- Igra je strogo offline: nema dnevnog izazova, online tabela ni backenda.
- Prvo radimo beskonačni mod. Karijera sa oko 100 nivoa dolazi tek kad je on gotov.
- Igra je globalna: tekst je na engleskom, a ostali jezici idu preko prevoda.
- Izgled i zvukovi su kao u React prototipu: tamna tema, Fredoka font, jake boje vozova.
- Prototip je u React + Canvas, bez game engine-a. Logika (`core.js`) je odvojena od crtanja, pa se prenosi u Dart. Autopilot ide duplo brže.
- Flutter je počeo 29.11. (Nick: „spoji sve u jednu igru“): jedna aplikacija sa dva moda, beskonačni i vožnja. `flutter-guidelines` je subrepo (`guidelines/`) i mora se poštovati.
- Testovi: bez unit testova i bez ičega što usporava build. Pišemo samo testove glavnih funkcionalnosti igre (`test/endless_game_test.dart`, `test/ride_game_test.dart`).

## Ekran i mapa
- Igra se igra u landscape modu (svijet 720×400). Tuneli su lijevo, stanice desno, vozovi idu s lijeva na desno. Aplikacija je zaključana na landscape.
- Bez križanja pruga.
- Ista šansa: do svake stanice vodi isti broj skretnica. Zato je broj stanica uvijek 2, 4 ili 8, bez trosmjernih skretnica.
- Početna mapa: jedan glavni tunel lijevo na sredini, prva skretnica, pa po jedna skretnica za gornji i donji par. Do svake od 4 stanice vode 2 skretnice. Stanice su odozgo: crvena, žuta, plava, zelena.
- Mapa sa 8 stanica (level 4): do svake stanice vode 3 skretnice. Stanice su odozgo: crvena, bijela, žuta, ljubičasta, plava, narandžasta, zelena, crna. Svih 8 boja mora biti jasno različito, bez sličnih nijansi (zato crna i bijela, a ne roze i tirkizna), i susjedne stanice nikad nisu slične. Crni vozovi i stanice imaju svijetli obrub da se vide na tamnoj pozadini. Mreža izgleda kao razgranato stablo: skretnice su razmaknute, a stanice čine izraženu krošnju (polukrug: srednje stanice su najdalje desno, a krajnje su dosta pomjerene ulijevo). Stanice su malo manje. Prelaz sa 4 na 8 ide uz animaciju širenja mape, kad se pruga isprazni.
- Gornja i donja grana su simetrične, kao u ogledalu.
- Pruga od tunela do prve skretnice je duga, a vrijeme za reakciju se računa od izlaska voza iz tunela.
- Stanice su stanične zgrade sa satom i lučnim ulazom, a stoje desno od kraja pruge.

## Skretnice
- Skretnica se nikad ne zaključava. Voz koji je prešao skretnicu ide svojim putem, pa tap utiče samo na sljedeći voz.
- Na skretnici je bijeli krug sa strelicom smjera. Pored nje je poluga (postolje, polukrug, ručka sa žutom kuglom, po Nickovoj slici). Poluga je nagnuta na jednu stranu za gornji put, a na drugu za donji, i pri tapu se prebaci uz kratku animaciju.
- Prebacivanje ima zvuk mehaničke poluge: metalni „klak“, kratko klizanje pa težak udar reze.
- H prečka, ljestve, popravne šine i rezervne (duple) kućice su izbačeni.

## Pravila igre
- 3 života. Život se gubi samo kad voz uđe u pogrešnu stanicu, pa su 3 pogrešna voza kraj igre.
- Sudari se nikad ne dešavaju, šta god igrač uradio (detalji su pod „Garancija“).
- Voz koji je skrenuo pogrešno trepće i ide do stanice u koju ga pruga vodi.
- Brzina i gustina dolazaka rastu sa brojem dostavljenih vozova, sve vrijeme.
- Kombinacija: svakih 5 tačnih dostava zaredom diže množilac bodova (do x5).
- Na ekranu nema kartice sa sljedećim vozom ni brojača do sljedeće novine. Gore su samo bodovi, životi i „Level N of 4“. Na pauzi je spisak levela.
- Semafor, novčići i reklame nisu u MVP-u.

## Leveli (breakpointi)
- Sve vrijednosti beskonačnog moda su na jednom mjestu (`lib/app/endless/domain/endless_config.dart`).
- 1. Start: jedan tunel, 4 stanice, obični, dvobojni i rijetki dugini vozovi.
- 2. Brzi vozovi (od 10 dostavljenih).
- 3. Teretni vozovi (od 20).
- 4. Osam boja (od 35): mapa se proširi na 8 stanica. Igra tada kreće SPORIJE da se igrač navikne (brzina 65%, razmak između vozova 160%, više vremena za reakciju), pa se kroz 20 vozova postepeno vrati na normalnu krivu. Podešava se u `ease` tog levela.

## Vozovi
- Obični: 3 vagona. Teretni: dug (6 vagona) i spor, otvoreni vagoni sa teretom. Brzi: kratak (2 vagona) i brz.
- Dvobojni voz (npr. crveni i žuti vagoni) smije u bilo koju od svoje 2 boje. Dugin voz je rijedak i smije svugdje.
- Izgled: lokomotiva ima zaobljen nos, tamniju kabinu, vjetrobran i far. Putnički vagoni imaju krov sa ventilacijom, a brzi voz ima oštriji nos i bijele pruge. Između vagona su spojnice.

## Brzi voz
- PRAVILO: pauza (2 s bez novog voza) → tunel blica neutralnom bijelom bojom (oko 1,8 s) → brzi voz izleti → dok god ne uđe u stanicu, nijedan drugi voz ne izlazi.
- Boja brzog voza se ne zna unaprijed i nikad nije ista kao boja voza prije njega.
- Dok je brzi voz najavljen ili na pruzi, čuje se samo njegov zvuk (upozorenje + sirena). Ostali zvukovi, i poluga, tada ćute.
- Nema zvuka kad voz uđe u stanicu.

## Rush sesije
- Uz animaciju (tunel i njegova pruga se pojave) i natpis „Rush!“ uključi se dodatni tunel, gore ili dole lijevo.
- Dodatni tunel pošalje 5 vozova, sačeka da njegov posljednji voz izađe na glavnu prugu, pa nestane.
- Od 30 dostavljenih vozova rush ponekad uključi oba dodatna tunela odjednom, i svaki pošalje 5 vozova.
- Dodatni tuneli se spajaju u glavnu prugu prije prve skretnice (odozgo i odozdo). Zato nema ukrštanja, a šansa za svaku stanicu ostaje ista.
- Config `rush`: prvi rush poslije 8 vozova, 14 vozova između dva rusha, 5 vozova po tunelu, dupli od 30 vozova sa šansom 40%.

## Garancija: nikad nemoguća situacija i nikad sudar
- Pruga je graf. Do svake stanice iz svakog tunela postoji tačno jedan put, pa boja voza određuje put.
- Bez sudara: svaki voz unaprijed rezerviše sve puteve kojima bi uopšte mogao proći (bilo koji položaj skretnica). Voz se pušta tek kad se ni na jednom čvoru ne preklapa sa drugima i ni na jednoj dionici ne bi nikog prestigao. Pogrešno skrenuti voz ostaje u rezervacijama, pa ni greška ne može izazvati sudar.
- Rješivost: voz se pušta samo ako postoji raspored tapova jednim prstom sa dovoljno vremena za reakciju za sve vozove na pruzi.
- Ako voz ne može fer da izađe, poslije 2 s bira se drugi voz.
- Test (`node test.js`, bez dodatnih paketa): savršen, nasumičan i nemaran igrač (povremeno pogrešan tap), plus „brutalna“ podešavanja na svakom levelu, sa brzim vozovima, rushom i 8 boja. Rezultat: 0 sudara u desetinama hiljada vozova, savršen igrač nikad ne gubi život, i brzi voz nikad nije iste boje kao prethodni.

## Za kasnije
- Karijera sa oko 100 nivoa.
- Novčići i reklame.
- Ranžiranje kao poseban mod.

## Mod 2: vožnja (29.11.)
Prvo napravljen kao web prototip, pa prenesen u Flutter.
- Tvoj voz (lokomotiva i 3 putnička vagona) ide sam s lijeva na desno, kamera ga prati, a pruga se generiše ispred. Pozadina (brda) se kreće sporije od pruge, drveće uz prugu ide istom brzinom.
- Raskrsnica: pruga se dijeli na 2, 3 ili 4 kraka (najviše 4, Nick 29.11.), svaki krak prođe pored jedne stanice, pa se spoje nazad. Bez ukrštanja. Broj krakova raste kroz levele.
- Svaki vagon nosi putnike jedne boje (vagon je te boje). Prije raskrsnice stoji tabla sa po jednim redom za svaki krak, odozgo prema dole, i bojom stanice na tom kraku.
- Tačno jedan krak vodi do stanice čija je boja u vozu. Tu putnici izađu, uđu novi druge boje (vagon promijeni boju), i dobiješ bodove. Pogrešna stanica = gubiš život. 3 života, kombinacija kao u beskonačnom modu.
- Biranje kraka (29.11.): tap na krak ili na red table bira baš taj krak; tap bilo gdje drugo pomjera polugu na sljedeći krak, odozgo prema dole, pa ukrug (na računaru i Space, strelice gore/dole). Poluga i bijeli krug sa strelicom stoje kod skretnice, isti kao u beskonačnom modu, sa istim metalnim „klak“ zvukom. Na tabli je žutim okvirom označen krak na koji poluga trenutno pokazuje. Vrijeme za reakciju se i dalje računa kao da igrač tapka ukrug, pa je uvijek dovoljno.
- Pokloni (Nick, 29.11.; Nick, 3.12.: češće, od 3. raskrsnice, dvije ispravne pruge 30% a mamac 12%). Ponekad su dvije pruge ispravne (obje boje su u vozu) i na jednoj čeka poklon. Ponekad poklon stoji na pogrešnoj pruzi kao mamac: ko ga uzme, gubi život, a poklon nestaje („Trap!“). Poklon je život (+1, a pri punim životima +50 poena) ili raketa: voz ide 3x brže najmanje 4 s, svaka pruga je ispravna, ništa ne oduzima život, barijere se razbijaju i poeni teku. Raketa se gasi tek odmah poslije skretnice, pa sljedeća raskrsnica dobija puno vrijeme pri normalnoj brzini. Na raskrsnici sa poklonom nema radova.
- Još tri poklona (Nick, 29.11.), isto pravilo: na ispravnoj pruzi ili kao mamac na pogrešnoj. Štit: traje 6 s (pred kraj blinka) i dok traje nijedna greška (pogrešna stanica, zatvorena pruga, podignut most) ne oduzima život; oko voza je plavi mjehur; novi štit produžava trajanje. Usporenje: 6 s voz ide upola brže (samo više vremena, nikad manje). Magnet: 5 s; pravu prugu i dalje moraš izabrati, a na pravoj stanici magnet uz animaciju povuče u voz putnike sa svih perona te raskrsnice (poeni za sve).
- Poklon vagon (Nick, 29.11.): na kraj kompozicije se doda vagon u boji koja fali, pa je više pruga ispravno. Traje 12 s. Odlazi kad njegovi putnici izađu (jednom) ili kad mu istekne vrijeme; tada se otkači čim nijedna stanica pred tobom više nema njegovu boju (tabla se nikad ne mijenja ispod tebe). Udio poklona: život 20%, raketa 20%, štit 17%, vagon 17%, usporenje 13%, magnet 13%.
- Putnici na peronu (Nick, 29.11.): na svakoj stanici čeka 1 do 3 putnika; ukrcaju se kad stanicu poslužiš, a poeni su 10 × broj putnika × kombo.
- Tuneli (od 14. raskrsnice, rijetko: 7%; Nick, 29.11.): dug mrak, tabla se NIKAD ne vidi prije ulaska ni u tunelu; stoji iza izlaza. Ulaz je dovoljno daleko da je tabla van ekrana kad voz uđe. Poslije izlaza igrač ima 95% uobičajenog vremena (5% manje), nikad manje (Nick, 29.11. 14:05). U tunelu nema radova ni rusha. Raskrsnica odmah iza tunela ima samo 2 kraka (Nick, 29.11.).
- Dan i noć: puni krug na svakih 50 raskrsnica (Nick, 3.12.: sporije; dan, sumrak, noć sa zvijezdama i mjesecom, zora). Samo izgled. Pozadina: planine sa snijegom i oblaci (miruju, da ne trzaju), ptice po danu; drveće i žbunje stoje na grebenu brda i kreću se zajedno s njim.
- Mostovi (Nick: oboje, 29.11.): rijeka ponekad prelazi ispod obične pruge između raskrsnica (samo izgled). Od 20. raskrsnice dio radova je pokretni most: rijeka prelazi preko raskrsnice, a most na jednoj pruzi se podigne dok prolazi čamac. Ista pravila i isto vrijeme kao radovi: ko ode tamo, gubi život („Bridge up!“); važe ista pravila kao za radove (ispod).
- Tajmeri efekata (Nick, 3.12.): svaki poklon sa trajanjem (raketa, štit, usporenje, magnet, vagon) ima isti čip ispod poena: ikonica poklona + traka koja ističe u boji efekta. Više efekata stoji jedno do drugog, uvijek istim redom (raketa, štit, usporenje, magnet, vagon). Zadnje 2 s čip trepće, a na 2 s i 1 s čuje se tih „tik“ (samo ako su efekti uključeni). Novi isti poklon samo napuni traku (vagon kao i ranije: dok postoji, novi vagon daje poene). Raketa čeka do sljedećeg grananja, pa joj čip stoji na nuli dok ne završi.
- Rijeka (Nick, 3.12.): ne ide ravno od vrha do dna. Izvire u podnožju brda (malo brdo sa kamenim izvorom, vezano za prugu, pa ne klizi sa pozadinom), uska je na izvoru, vijuga, ispod pruge (i ispod svih krakova kod pokretnog mosta) ide pravo ispod mosta, pa vijuga dalje i izlazi na dno ekrana. Drveće ne raste u rijeci.
- Spojnice (Nick, 3.12.): lokomotiva i vagoni su spojeni čeličnom rudom sa kukom u sredini, a na svakom spojenom kraju vagona vire dva odbojnika.
- Štit oko voza (Nick, 3.12., novi dizajn): energetska kapsula koja prati voz i po krivini, svijetli rub, blago saće unutra, svjetlosni talas koji ide od kraja ka lokomotivi i jači sjaj ispred lokomotive. Crta se ispod voza, pa vagoni ostaju jasni. Pri uzimanju se kratko raširi, zadnju sekundu treperi.
- Info ekran, „Pazi na“ (3.12.): tunel je posebna rečenica i jasno piše da nije prepreka (samo se u njemu ne vidi tabla).
- Radovi i dignut most (Nick, 29.11. 14:36) dolaze samo na raskrsnicu sa dvije ispravne pruge: zatvori se jedna od njih (druga ostaje slobodna) ili neka pogrešna, da zbuni. Jedina ispravna pruga se nikad ne zatvara, pa zaobilaznice više nema.
- Muzika u pozadini (sintetizovana, vrti se dok se igra, tiho) i povremeno truba voza (svakih 18–35 s). Muzika i zvučni efekti se isključuju posebno, u postavkama.
- Brzinomjer (Nick, 29.11.): gore desno ispod srca, mali (ne smije zaklanjati vagone). Voz kreće sa 50 km/h (Nick, 3.12.); svaki tap na brzinomjer dodaje 10 km/h, ručno najviše do 100 km/h (do prvog tapa svijetli i piše „TAP +“). Sam raste 4 km/h po raskrsnici do 400 km/h. Skala (Nick, 3.12.: početak je bio prespor, 50 km/h je ubrzano za oko 30%): px/s = 78 + 0,875 × km/h (50 km/h = 122 px/s, 200 km/h = 253 px/s, 400 km/h = 428 px/s). Raketa najviše 750 px/s. Svaka raskrsnica se gradi za trenutnu brzinu + 30 km/h, a voz nikad ne ide brže nego što je raskrsnica ispred građena. Pri velikoj brzini tabla stoji dalje od skretnice. Pamti se najveća brzina partije i prikazuje na kraju igre.
- Raketa (Nick 15:10): kad se završi, sljedeće dvije raskrsnice imaju polugu već na ispravnoj pruzi, a radovi na njima ne zatvaraju prugu na kojoj je poluga.
- Nove stvari prvo idu u testnu React aplikaciju; Flutter tek kad Nick odobri (29.11.).
- Leveli (po broju raskrsnica): 1. Start (2 kraka, 6 boja), 2. Tri pruge (od 8, samo ponekad: otprilike svaka četvrta raskrsnica ima 3 kraka; Nick, 29.11.), 3. Radovi na pruzi (od 16), 4. Rush (od 30), 5. Četiri pruge (od 45, 8 boja, raskrsnice sa 2, 3 i 4 kraka, 4 kraka otprilike svaka peta). Za 4 kraka treba 8 boja: 4 boje koje mogu biti u vozu i po jedna za svaki pogrešan krak. Brzina i gustina raskrsnica rastu sve vrijeme.
- Radovi: u zadnji čas (ali na vrijeme, vidi garancije) na jedan krak padne barijera, uz zvuk upozorenja, a na tabli se ta boja precrta. Ulazak u zatvoren krak = gubiš život. Radovi dolaze samo kad postoje dvije ispravne pruge.
- Rush dionice: 5 raskrsnica zaredom sa skoro bez razmaka, uz natpis „Rush!“.
- Garancije (testirane): tabla nikad ne laže i nikad se ne mijenja, uvijek postoji tačno jedan tačan krak, igrač uvijek ima bar `react` sekundi plus `tapSpacing` za svaki dodatni krak (više tapova), od trenutka kad poluga pređe na tu raskrsnicu i tabla je na ekranu, ništa se ne generiše na ekranu, a savršen igrač nikad ne gubi život.
- Sve vrijednosti su u jednom configu (`lib/app/ride/domain/ride_config.dart`).
- Za kasnije: noćna vožnja (vidi se samo dio pruge pod farom), teretni zadatak.
- Izgled pruge i boje (Nick, 29.11. 18:04–18:54; testna app v15–v17): svijetlosivi tucanik, tamni pragovi (vezani za svijet, ne klize sa ekranom) i bijele šine sa tamnom ivicom. Danju plavo nebo, zelena brda i sunce; noć tamna. Dan i noć se smjenjuju svakih 20 raskrsnica. Vagoni su veći (32×22, razmak 37). Boje vagona koje se jasno razlikuju: crvena, žuta, bijela, crna, plava, zelena, a za 4 kraka još narandžasta i roze (umjesto ljubičaste).
- Tap na brzinomjer odmah dodaje 10 km/h (do 100). Zato se svaka raskrsnica gradi i za brzinu koju tapovi mogu dostići.
- Veći voz i noć (Nick, 29.11. 19:11; testna app v18): vagoni i lokomotiva 42×28, razmak 48. Noć je tamnoplava, sa mjesecom koji nije pun nego djelimično zaklonjen (Nick, 3.12.; sjaj i krateri) i 80 zvjezdica koje trepere, neke veće sa krstićem. Boje ostaju 8: šest osnovnih (crvena, žuta, bijela, crna, plava, zelena) i za 4 kraka narandžasta i roze.

## Flutter aplikacija (29.11.)
- Samo landscape, preko cijelog ekrana. Svijet je 720×400 i skalira se na ekran.
- Izgled je isti kao u prototipovima: tamna tema, Fredoka font (ugrađen u aplikaciju, jer je igra offline), iste boje vozova.
- Zvukovi se sintetizuju u Dartu isto kao u prototipu, bez zvučnih fajlova.
- Tune panel i autopilot iz prototipa nisu u aplikaciji; vrijednosti se mijenjaju u config fajlovima.

## MVP za prodavnice (Nick, 29.11. 15:10)
- Beskonačni mod je sakriven (ruta zakomentarisana u `main.dart` i `app_routes.dart`); kod i testovi ostaju u repou.
- Početni ekran (kao u Asocijacijama): app bar sa nazivom i tri ikonice (Kako se igra, Predlozi, Postavke), ispod veliko stilizovano dugme Play sa rekordom, a ispod rang lista svih vremena (Nick, 3.12.: bez sedmične; top 20, igrač istaknut, a ako je izvan top 20 njegov red sa mjestom ispod liste). Na Androidu se lista čita direktno iz Play Games (MainActivity.kt, bez avatara, vremensko ograničenje 15 s); greška pokazuje kod koji vrati Play Games.
- Kako se igra: cilj, kontrole, pokloni, na šta paziti i opcije.
- Predlozi: tekst do 1000 znakova ide u Firestore kolekciju `suggestions` (anonimni Firebase korisnik, jezik, platforma, vrijeme). Firebase se pokreće pri startu aplikacije (vidi Firebase ispod); ako ne uspije, igra radi i bez njega, a slanje pokuša ponovo.
- Postavke: muzika, zvučni efekti (odvojeno) i jezik (jezik telefona ili izabran).
- Jezici: en, sr (latinica, ekavica), es, pt, fr, de, it, ru, tr, zh, ja, ko, hi.
- Rang lista: Game Center + Google Play Games (paket `games_services`). ID-jevi su u `lib/app/leaderboard/data/leaderboard_ids.dart`; dok su prazni, piše „Rang lista stiže uskoro“ i ništa se ne šalje. Najbolji neposlati rezultat se čuva i šalje kad ima interneta.

## Firebase (Nick, 3.12.)

- Samo Android. Projekat `train-switcher-9a86f`, `android/app/google-services.json` je u repou (Firebase API ključ nije tajna).
- Firebase Core se pokreće u `main` prije `runApp`; greška pri pokretanju ne zaustavlja igru.
- Analytics: samo automatski događaji i prikazi ekrana (rute), bez vlastitih događaja.
- Analytics ne čita Advertising ID (AD_ID dozvola uklonjena u manifestu, bez signala za personalizaciju reklama), jer igra nema reklama; u Play Consoleu je Advertising ID = Ne (3.12.).
- Crashlytics: sve Flutter greške (i asinhrone) idu u Crashlytics; u debug buildu prikupljanje je isključeno.
- Politika privatnosti i stranica podrške su u `hosting/` i idu na Firebase Hosting (`train-switcher-9a86f.web.app/privacy`), Nick, 3.12.

## Grane (29.11.)

- Svi PR-ovi se merdžaju u `develop`. U `main` ide samo kad je spremna prva verzija (Nick, 29.11.).

## Ime (30.11.)

- Konačno ime (Nick, 30.11.): **Train Switcher: Rail Rush** (naslov na storeu). Na ekranu telefona i u igri piše kraće „Train Switcher“, na svim jezicima.
- Package ID / bundle ID: `com.nb.trainswitcher` (ne mijenja se poslije objave). Dart paket ostaje `switchman` (interno, ne vidi se).

## Ikonica i grafika za store (3.12.)

- Nick je izabrao prijedlog A: dnevni pejzaž, žuti voz ide ka skretnici (bijeli krug sa strelicom) koja ga šalje na žutu stanicu, gore crvena stanica.
- Android adaptivna ikonica (`mipmap-anydpi-v26/ic_launcher.xml`: background = nebo i brda, foreground = pruge, voz, stanice; monochrome za teme na Androidu 13+), stara `ic_launcher.png` u svim mipmap veličinama.
- Za Play Console: `store/icon-512.png` i `store/feature-graphic.png` (1024x500, naslov fontom Fredoka).

## Faza A: kombo, rekord, vibracija, tutorijal (Nick, 3.12.)

- Kombo: svakih 5 tačnih stanica zaredom množilac raste do x5. Bedž sa množiocem i crticama niza stoji lijevo od poena; pri rastu iskoči uz akord (x2 do x5), pri gubitku „Kombo izgubljen“ i silazni ton. Štit čuva niz.
- Ekran rekorda: na novi rekord konfete, fanfara i vibracija, „+N više od starog rekorda“, najveća brzina i najduži niz, pa mjesto na rang listi (sva vremena) i koliko poena fali do sljedećeg mjesta. Bez interneta piše da rezultat ide čim bude interneta. Dugme Podijeli (tekst sa poenima i brzinom).
- Kraj partije bez rekorda: ispod poena „Do rekorda je falilo N“. Dugmad rade tek 0,8 s posle kraja, da slučajni tap ne pokrene novu partiju.
- Ocjena u Google Playu: pita se posle novog rekorda, tek od 5. partije i najviše jednom u 30 dana.
- Vibracija: gubitak života, kraj igre, rekord, poklon, štit koji spasi, rast komba. U postavkama se isključuje (podrazumijevano uključena).
- Tutorijal u prvoj partiji: 3 vođena čvora sa 2 pruge, bez tunela, radova i mamaca. Na prva dva voz čeka dok poluga nije na pravoj pruzi (prsten oko reda na tabli i prst), treći igrač radi sam. Greška u tutorijalu ne oduzima život. Dugme „Preskoči uputstvo“; u postavkama „Ponovi uputstvo“.
- Savjeti: prvi put kad se pojavi poklon, mamac, 3 ili 4 pruge, radovi, most, tunel, kombo ili greška, jednom kratak red na vrhu ekrana.
- Statistika se već bilježi lokalno (partije, stanice, putnici, pokloni, izbjegnuti mamci, tuneli, km, vrijeme, najduži niz, najveća brzina, najdalji čvor); ekran statistike dolazi u 1.1.

## Reklame (Nick, 3.12.)

- Od verzije 1.1, prvo izdanje je bez reklama. Plan: nagradne (nastavak sa 1 životom jednom po partiji, dupla dnevna nagrada, start sa štitom do 3 puta dnevno) i preko cijelog ekrana najviše svaka 3. partija, najmanje 3 minuta razmaka, nikad u prvih 5 partija, bez banera.

## Faza B, verzija 1.1: statistika, dostignuća, dnevna nagrada, zadaci, podsjetnik (Nick, 4.12.)

- Početni ekran: gore ikonice Dostignuća (Googleov ekran; dok ID-jevi nisu uneseni piše „Dostignuća stižu uskoro“) i Statistika. Ispod „Igraj“ dugme „Današnji zadaci“ sa 3 zvezdice i red „Sledeća partija počinje sa: …“.
- Statistika: 12 pločica 4 u redu (partije, putnici, tačne stanice, pređeni put, vreme vožnje, rekord, najduži niz, najveća brzina, najdalja raskrsnica, pokloni po vrsti, izbegnuti mamci, tuneli). Samo na telefonu.
- Dostignuća: 17 (1.000 bodova, „National Line“ 200). Šalju se na kraju partije; postepena dobijaju ukupan broj iz statistike (setSteps). Ono što nije poslato (npr. bez interneta) šalje se posle sledeće partije. ID-jevi u `AchievementIds`; prazan ID se ne šalje. Uvoz u Play Console: `play-store/dostignuca/` u projektnim fajlovima.
- Dnevna nagrada: prvi ulazak u danu, posle tutorijala; 7 dana zaredom (1 štit, 2 usporenje, 3 vagon, 4 štit, 5 raketa, 6 magnet, 7 štit + raketa + zlatni izgled za garažu), propušten dan vraća na dan 1. Bonus ide u sledeću partiju (1,5 s posle starta, kao poklon); neiskorišćen bonus ostaje, ista vrsta zadržava duži.
- Dnevni zadaci: 3 dnevno iz 11 vrsta, izbor po datumu; svaki daje zvezdicu (garaža 1.2). Urađeni zadaci se pokažu na kraju partije.
- Podsetnik: jedna lokalna notifikacija u 18 h samo u danima bez partije; dozvola (Android 13+) se traži jednom, posle prve partije; isključuje se u podešavanjima.
- Motor: `RideGame(bonus: …)` i `revive()` (nastavak sa 1 životom, jednom po partiji, kombo od nule, 3 s štita).

## Reklame u Flutteru, verzija 1.1 (Nick, 3.12. i 4.12.)

- Sve ide kroz `AdsRepository` (`app/ads`). Pri svakom pokretanju prvo UMP pristanak, pa AdMob SDK samo kad `canRequestAds()` dozvoli. Kad UMP traži, u podešavanjima je „Privatnost reklama“.
- Nagradne (samo kad igrač izabere, zeleno dugme sa ▶):
  - nastavak: kad padne zadnji život, posle 1,1 s 5 s ponuda „Nastavi sa 1 životom“, jednom po partiji, nikad u tutorijalu i samo kad je reklama spremna; kombo od nule, 3 s štita, ista partija ide dalje;
  - dnevna nagrada „Udvostruči“: dvostruko trajanje; ako reklama ne može, prozor ostaje i „Uzmi“ radi;
  - „Kreni sa štitom“ ispod „Igraj“ kad ne čeka bonus, posle tutorijala, najviše 3 dnevno; štit samo za partiju koja odmah kreće.
- Preko cijelog ekrana: samo kad se napušta kraj partije („Igraj ponovo“ / „Meni“), najviše svaka 3. partija, najmanje 3 min razmaka, nikad u prvih 5 partija ni minut posle nagradne. Vrijednosti u `AppBehaviorConfig`. Bez banera.
- ID-jevi iz `config/env.json` (`ADMOB_APP_ID`, `ADMOB_REWARDED_ID`, `ADMOB_INTERSTITIAL_ID`, primjer `config/env.example.json`); bez fajla Googleovi test ID-jevi. App ID ide u manifest iz istog fajla (build.gradle.kts). U workflow-u secret `ADMOB_ENV_JSON`; production build bez njega pada.
- Advertising ID se vraća (AD_ID dozvola), analitika ga i dalje ne koristi.

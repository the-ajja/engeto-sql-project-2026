# README

# Projektová dokumentace: Analýza mezd a cen potravin v ČR (2006–2018)

**Autor:** Alena Thelenová  
**Nástroj:** PostgreSQL / dBeaver  

## 1. Úvod

Cílem projektu je analyzovat dostupná data o cenách potravin a mzdách v České republice v období let 2006-2018. Projekt se zaměřuje na srovnání růstu mezd v jednotlivých odvětvích, analýzu kupní síly u konkrétních druhů potravin, meziročních změn cen potravin a mezd a zkoumá vliv růstu či poklesu HDP na mzdy a ceny potravin.

## 2. Struktura odevzdaných souborů

Projekt se skládá z následujících SQL skriptů:
1. `01_t_alena_thelenova_project_sql_primary_final.sql`: Tvorba sjednocené tabulky mezd a cen.
2. `02_t_alena_thelenova_project_sql_secondary_final.sql`: Tvorba tabulky evropských ekonomik (HDP, GINI, populace).
3. `03_question_1.sql`: Analýza meziročního růstu mezd v jednotlivých odvětvích.
4. `04_question_2.sql`: Výpočet kupní síly pro chléb a mléko.
5. `05_question_3.sql`: Identifikace kategorie potravin s nejpomalejším nárůstem cen.
6. `06_question_4.sql`: Porovnání meziročního nárůstu cen potravin a mezd.
7. `07_question_5.sql`: Analýza vlivu HDP na ceny a mzdy.
8. `README.md`: Tato dokumentace.

## 3. Metodika a zpracování dat

Proces přípravy dat byl rozdělen na fázi explorace, čištění a následného modelování do finálních tabulek. Klíčovým cílem bylo zajistit, aby data byla v čase metodicky srovnatelná a nebyla zkreslena neúplnými záznamy nebo metodickými rozdíly v měření.

### 3.1 Primární tabulka (`t_alena_thelenova_project_sql_primary_final`)

Tato tabulka sjednocuje data o mzdách a cenách potravin do jednotné struktury pro účely meziročního srovnání kupní síly a mzdových trendů.

**Logika výběru a čištění dat:**
* **Časový rámec:** Pro analýzu bylo zvoleno období let **2006–2018**, které představuje průnik dostupných dat v obou zdrojových tabulkách.
* **Fixní nákupní koš:** Pro zajištění 100% srovnatelnosti v čase byla vyřazena kategorie *"Jakostní víno bílé" (kód 212101)*, u které byla data dostupná až od roku 2015. Tím byl vytvořen stabilní koš 26 druhů potravin sledovatelný v celém období.
* **Metodika mezd (FTE):** Byl zvolen přepočtený počet zaměstnanců na plnou pracovní dobu (kód 200). Tento přístup eliminuje zkreslení průměrné mzdy způsobené částečnými úvazky.
* **Konzistence odvětví a regionů:** Z analýzy byly vyřazeny záznamy bez uvedeného odvětví (u mezd) a záznamy bez kódu regionu (u cen). Tím bylo zamezeno zahrnutí celorepublikových průměrů přímo do zdrojových dat, což by vedlo k metodické chybě při následném seskupování.

**Technické řešení (Modelování):**
* **Struktura Long Format:** Data byla sjednocena vertikálně pomocí operace `UNION ALL`. Mzdy i ceny jsou uloženy ve společných sloupcích, přičemž rozlišení typu záznamu zajišťuje sloupec `data_type`.
* **Zajištění kompatibility (Casting):** Rozdílné sady atributů u cen a mezd byly ošetřeny explicitním přetypováním (např. `NULL::FLOAT` pro chybějící cenové parametry u mzdových záznamů). Tím byla zachována integrita schématu bez ztráty informací o balení a jednotkách potravin.
* **Sjednocení granularity:** Původní měsíční data (ceny) a kvartální data (mzdy) byla agregována na jednotnou **roční úroveň** (průměr hodnot) pomocí funkce `DATE_PART`.

### 3.2 Sekundární tabulka (`t_alena_thelenova_project_sql_secondary_final`)

Tabulka slouží pro kontextuální analýzu vlivu makroekonomických ukazatelů (HDP, populace) v rámci evropského regionu.

**Logika výběru a vymezení dat:**
* **Identifikace entit:** Propojením tabulek `economies` a `countries` přes `INNER JOIN` byly automaticky odstraněny nadnárodní celky a agregáty (např. *Arab World*, *Euro area*), čímž v datasetu zůstaly pouze suverénní státy.
* **Geografický a časový rozsah:** Výběr byl omezen výhradně na **evropské státy** a časové období **2006–2018** pro zajištění přímé srovnatelnosti s primární tabulkou.
* **Kvalita dat:** Míra chybějících hodnot u HDP (cca 6 %) byla vyhodnocena jako akceptovatelná, neboť analýza sleduje meziroční trendy růstu, nikoliv absolutní souhrnné hodnoty. Index GINI byl zahrnut pro úplnost makroekonomického přehledu i přes vyšší podíl chybějících hodnot (21 %).

**Technické řešení:**
* **Ošetření chybějících hodnot:** U států, které prošly filtrem, ale postrádaly bližší regionální zařazení, byla využita funkce `COALESCE`, která tyto hodnoty nahradila označením `'Unknown Europe'`.
* **Metriky:** Hodnoty HDP jsou ponechány v amerických dolarech (USD). Vzhledem k zaměření analýzy na dynamiku růstu (meziroční procentuální změna) je tento formát vyhovující a nevyžaduje měnové převody.

### 3.3 Analytické metody a výpočty

Při následné analýze a hledání odpovědí na výzkumné otázky byly využity následující technické postupy:

* **Analytická funkce `LAG`:** Byla prioritně využita pro výpočet meziročních změn (mezd, cen i HDP). Tato funkce umožňuje přistupovat k hodnotám předchozího období v rámci jednoho řádku, což výrazně zvyšuje přehlednost a výkon dotazů.
* **Výpočty trendů:** Meziroční nárůsty a poklesy byly počítány jako relativní procentuální změna. Pro zajištění přesnosti a korektního zaokrouhlování bylo využito přetypování vypočtených hodnot na datový typ `::NUMERIC`.
* **Pomocné pohledy (`VIEW`):** Pro první výzkumnou otázku byl vytvořen pomocný pohled, který sjednotil výpočet mzdového růstu. Tím byla zajištěna konzistence výsledků u různých dílčích pohledů na stabilitu odvětví.

## 4. Odpovědi na výzkumné otázky

### 4.1 Otázka 1: Rostou v průběhu let mzdy ve všech odvětvích, nebo v některých klesají?

Ve sledovaném období 2006–2018 byl u všech 19 sledovaných odvětví potvrzen dlouhodobý růstový trend. Přestože v celkovém souhrnu mzdy rostou, detailní pohled na meziroční změny odhalil, že tento růst nebyl zcela lineární. Z celkového počtu 228 meziročních srovnání bylo zaznamenáno **25 případů poklesu (cca 11 % všech záznamů)**. Tyto poklesy nejsou rozprostřeny rovnoměrně, ale koncentrují se do specifických období a oborů.

**Rozdělení odvětví podle stability:**

- **Odvětví s ojedinělými výkyvy (Většina trhu):** Plných **16 z 19 odvětví** zaznamenalo v průběhu 13 let alespoň jeden meziroční pokles. U většiny z nich (např. *Stavebnictví* nebo *Ubytování, stravování a pohostinství*) šlo o krátkodobé, maximálně dvouleté korekce, po kterých následoval návrat k růstu.

- **Odvětví s vyšší citlivostí na ekonomický cyklus:** Nejvýraznější kolísavost vykázal obor **Těžba a dobývání** (4 roky poklesu) a **Výroba a rozvod elektřiny, plynu a tepla** (3 roky poklesu). Tato odvětví se ukázala jako nejvíce náchylná k vnějším ekonomickým vlivům a změnám cen komodit.

- **Odvětví s nepřetržitým růstem:** Pouze **3 odvětví** (konkrétně *Zpracovatelský průmysl, Zdravotní a sociální péče a Ostatní činnosti*) **ze sledovaných 19** dokázala růst bez jediného meziročního poklesu po celou dobu 13 let.

**Krizové milníky:** Z hlediska času byl nejkritičtější rok **2013**, kdy vlivem dozvuků ekonomické recese klesly mzdy meziročně v **11 odvětvích najednou**. Další koncentrované výkyvy lze sledovat v období po finanční krizi (roky 2009–2011), kdy meziročně klesalo vždy 3 až 4 odvětví současně.



### 4.2 Otázka 2: Kolik je možné si koupit litrů mléka a kilogramů chleba za první (2006) a poslední (2018) srovnatelné období v dostupných datech cen a mezd?

Porovnání kupní síly mezi lety 2006 and 2018 ukazuje, že v obou sledovaných kategoriích došlo k nárůstu dostupnosti potravin. V roce 2006 bylo možné si za průměrnou mzdu koupit cca **1 313 kg** chleba, v roce 2018 už **1 365 kg**. Pokud budeme kupní sílu sledovat u mléka, tak v roce 2006 to bylo cca **1 466 litrů** mléka, zatímco v roce 2018 už **1 670 litrů**.

### 4.3 Otázka 3: Která kategorie potravin zdražuje nejpomaleji (je u ní nejnižší procentuální meziroční nárůst)?

Na základě analýzy z průměrných meziročních změn v cenách lze určit, že nejpomaleji zdražující kategorií potravin mezi lety 2006 a 2018 byly **Banány žluté** s 0,81% růstem. Druhou a třetí nejpomaleji zdražující kategorií jsou **Vepřová pečeně s kostí** (0,99 %) a **Přírodní minerální voda uhličitá** (1,03 %). U dvou kategorií (**Cukr krystal; Rajská jablka červená kulatá**) je naopak trend mírně klesající ceny (-1,92 % a -0,74 %).

### 4.4 Otázka 4: Existuje rok, ve kterém byl meziroční nárůst cen potravin výrazně vyšší než růst mezd (větší než 10 %)?

 Analýza ukázala, že ve sledovaném období 2006–2018 **neexistuje rok, ve kterém by ceny potravin rostly o více než 10 % rychleji než mzdy.**

- **Nejvyšší rozdíl:** Nejvýraznější převaha růstu cen nad mzdami byla zaznamenána v roce **2013**, kdy rozdíl činil **6,65 %**.

- **Obecný trend:** Ve většině let byl rozdíl mezi růstem cen a mezd minimální, případně mzdy rostly rychleji než ceny.

### 4.5 Otázka 5: Má výška HDP vliv na změny ve mzdách a cenách potravin? Neboli, pokud HDP vzroste výrazněji v jednom roce, projeví se to na cenách potravin nebo mzdách ve stejném nebo následujícím roce výraznějším nárůstem?

Data ukazují, že česká ekonomika v letech 2006–2018 prošla několika fázemi, které potvrzují určité ekonomické zákonitosti:

- **Zpožděná reakce mezd na HDP:** Potvrdil se předpoklad, že trh práce reaguje na změny HDP se zpožděním. Například po propadu HDP v roce **2012 (-0,79 %)** došlo k reálnému snížení průměrných mezd až v roce **2013 (-1,56 %)**. Naopak ekonomický rozmach z let 2015–2017 odstartoval strmý růst mezd, který vrcholil v roce **2018 (7,7 %)**.

- **Specifické chování cen potravin:** Ceny potravin se jeví jako nejméně předvídatelný faktor. I v letech vysokého růstu HDP (2015) mohou ceny potravin klesat, což naznačuje vliv externích faktorů (např. dobrá úroda, globální ceny komodit).

- **Krizové roky:** Rok 2009 jasně demonstruje „šokové“ chování trhu, kdy prudký propad HDP vyvolal okamžitý deflační tlak na ceny potravin a následné dlouhodobé zamrznutí mzdového růstu v roce 2010.

## 5. Závěr

Cílem této analýzy bylo prozkoumat vztah mezi mzdami a cenami základních potravin v České republice v letech 2006–2018. Na základě zpracovaných dat lze formulovat následující závěry:

* **Růst kupní síly:** Ve sledovaném období došlo k celkovému nárůstu kupní síly obyvatel. Přestože ceny potravin v některých letech vykazovaly značnou volatilitu, tempo růstu průměrných mezd bylo ve většině odvětví natolik silné, že dostupnost základních surovin (jako je chléb a mléko) byla v roce 2018 vyšší než na začátku sledovaného období.
* **Stabilita trhu práce:** I přes ekonomickou recesi kolem roku 2013, která se projevila dočasným poklesem mezd v 11 odvětvích, se český trh práce ukázal jako stabilní. Pouze minimum odvětví (např. těžba a dobývání) vykazovalo vyšší míru kolísavosti, zatímco klíčové sektory jako zpracovatelský průmysl nebo zdravotnictví rostly nepřetržitě.
* **Vztah k HDP:** Potvrdila se hypotéza, že vývoj mezd reaguje na výkonnost ekonomiky (HDP) se zpožděním přibližně jednoho roku. Ceny potravin se naproti tomu jeví jako méně předvídatelné a ovlivněné spíše vnějšími faktory než čistým výkonem domácího HDP.
* **Datová integrita:** Technické zpracování dat v SQL (využití analytických funkcí, casting, long-format) umožnilo efektivní srovnání dříve nesourodých datových sad. Vyřazení nekonzistentních dat (např. kategorie vína) zajistilo, že výsledné trendy nejsou zkresleny chybějícími záznamy.

Analýza úspěšně propojila dříve oddělená data o mzdách a cenách potravin, čímž umožnila sledovat reálný dopad ekonomických změn na životní úroveň v České republice mezi lety 2006 a 2018. Výsledky potvrzují, že i přes dílčí krize zůstal dlouhodobý trend kupní síly pozitivní.

---
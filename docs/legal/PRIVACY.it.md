# Informativa sulla privacy · Mac Download Manager

<!--nav-->

[Termini di utilizzo](TERMS.it.md) · [Mac Download Manager](../i18n/README.it.md)

<sub>[English](../../PRIVACY.md) · [简体中文](PRIVACY.zh-Hans.md) · [繁體中文](PRIVACY.zh-Hant.md) · [Español](PRIVACY.es.md) · [Français](PRIVACY.fr.md) · [Deutsch](PRIVACY.de.md) · **Italiano** · [Português](PRIVACY.pt.md) · [Nederlands](PRIVACY.nl.md) · [Svenska](PRIVACY.sv.md) · [Polski](PRIVACY.pl.md) · [Čeština](PRIVACY.cs.md) · [Magyar](PRIVACY.hu.md) · [Română](PRIVACY.ro.md) · [Ελληνικά](PRIVACY.el.md) · [Русский](PRIVACY.ru.md) · [Українська](PRIVACY.uk.md) · [Türkçe](PRIVACY.tr.md) · [العربية](PRIVACY.ar.md) · [فارسی](PRIVACY.fa.md) · [עברית](PRIVACY.he.md) · [اردو](PRIVACY.ur.md) · [हिन्दी](PRIVACY.hi.md) · [বাংলা](PRIVACY.bn.md) · [தமிழ்](PRIVACY.ta.md) · [ไทย](PRIVACY.th.md) · [Tiếng Việt](PRIVACY.vi.md) · [Bahasa Indonesia](PRIVACY.id.md) · [Bahasa Melayu](PRIVACY.ms.md) · [Filipino](PRIVACY.fil.md) · [日本語](PRIVACY.ja.md) · [한국어](PRIVACY.ko.md)</sub>

<!--/nav-->

In vigore dal: 2026-12-30

## In breve

- L’autore non riceve, raccoglie, vende o condivide i tuoi dati.
- Non ci sono account, pubblicità o analisi d’uso, e l’autore non gestisce alcun server.
- I tuoi download, la cronologia e le impostazioni restano sul tuo Mac.
- L’app si collega solo ai siti da cui scarichi e ai servizi che scegli di usare.

Questa informativa riguarda Mac Download Manager (“l’app”) e la sua estensione per il browser.

## 1. Che cosa resta sul tuo Mac

- Download, link, indirizzi delle pagine di origine, impostazioni, file incompleti, abbonamenti, plug-in e identità dei server SFTP. Restano nella cartella Library/Application Support/FluxLocal finché non li elimini.
- Gli account che salvi in Opzioni → Accessi ai siti. Le password sono nel portachiavi di macOS e si usano solo per i siti che hai scelto. Nome utente e password inseriti per un singolo download restano solo in memoria, finché non esci dall’app.
- Le password degli archivi che salvi. Solo il tuo account del Mac può leggere quel file, ma non è cifrato.
- Statistiche: quanto è stato completato ogni giorno da ogni sito, per un massimo di 400 giorni. Puoi cancellarle nella loro pagina.
- La voce per i sottotitoli. Viene riconosciuta sul tuo Mac e mai caricata. macOS può scaricare un modello vocale da Apple.
- Le copie delle impostazioni, salvate solo dove scegli tu. Contengono abbonamenti, regole dei siti e cartelle, quindi trattale come private.
- Gli appunti vengono letti solo se attivi “Controlla gli appunti per trovare link di download”.
- Se scegli un comando rapido da eseguire dopo ogni download, riceve il file completato.

## 2. Estensione per il browser

Per trovare i video e gestire i download, l’estensione deve accedere alle pagine che apri in Chrome o in un altro browser basato su Chromium.

- Legge indirizzi dei video, qualità, titoli e tipi di risposta per mostrare il pulsante di download.
- Passa all’app sul tuo Mac il link, il nome, la dimensione, l’indirizzo della pagina di origine o il contenuto di ciò che scegli di scaricare.
- Per i file che richiedono l’accesso, lascia che sia il browser a scaricarli con la tua sessione attuale. Non legge e non salva cookie o password.
- Salva impostazioni come la posizione del pulsante e un numero casuale usato per riprendere i download.

L’estensione non invia nulla di tutto questo all’autore, non lo usa per la pubblicità e non lo vende. Rispetta i requisiti di uso limitato delle norme sui dati utente del Chrome Web Store. “Copia diagnostica” mette negli appunti solo versione dell’estensione, ora, nome del sito e stato del lettore, senza link completi. Decidi tu se condividerli.

## 3. Siti da cui scarichi

- L’app si collega direttamente al sito che ospita il file o il video e ai suoi server di contenuti. Possono vedere il tuo indirizzo IP e a volte l’indirizzo della pagina di origine, come quando usi un browser. Possono trovarsi in altri paesi e valgono le loro informative sulla privacy.
- Se imposti un proxy, i normali download di file passano da lì. Video, cattura di siti, elenchi di file, abbonamenti, plug-in, SFTP e BitTorrent non lo usano.

## 4. BitTorrent

- **Con BitTorrent altre persone possono vedere il tuo indirizzo IP e ciò che stai scaricando.** Per un torrent o un link magnet, l’app si collega ai suoi tracker, a chi condivide lo stesso contenuto e alla rete pubblica BitTorrent (DHT), a cui accede tramite dht.transmissionbt.com.
- I torrent privati non usano DHT. Gli indirizzi DHT recenti sono nella cartella FluxLocal. Se scegli di continuare a condividere, un torrent completato viene inviato finché raggiunge il rapporto scelto, per un massimo di 24 ore o finché non esci. Se non usi mai torrent o link magnet, nessuna di queste connessioni avviene.

## 5. Servizi che scegli di usare

- Quando scegli file da un link, l’elenco viene chiesto a GitHub, Hugging Face, Internet Archive, Google Drive, pixeldrain o al server che hai inserito.
- Quando togli i segmenti sponsorizzati, i primi quattro caratteri di un’impronta (SHA-256) dell’ID del video di YouTube vengono inviati a sponsor.ajay.app. L’app individua il tuo video sul tuo Mac.
- Gli abbonamenti contattano ogni indirizzo a cui ti sei abbonato una volta all’ora mentre l’app è aperta.
- Se attivi l’elenco pubblico dei tracker, viene scaricato da GitHub una volta al giorno. I torrent privati non lo usano.
- Se attivi il controllo della versione, l’app chiede a GitHub il numero dell’ultima versione una volta al giorno.
- I plug-in possono contattare i siti che dichiarano. L’app mostra questi siti prima che tu aggiunga un plug-in.

## 6. Telefono, riga di comando e assistenti IA

- Tutto questo è disattivato all’inizio. La riga di comando e l’interfaccia aria2 funzionano solo su questo Mac. È il tuo Mac a fornire la pagina per il telefono alla rete locale, senza passare da altri server.
- Le richieste del telefono sono firmate ma non cifrate, quindi altre persone sulla stessa rete possono vedere nomi di file e link. Le chiavi sono nella cartella FluxLocal e puoi revocare tutti i telefoni in qualsiasi momento.
- Un assistente IA che colleghi può vedere il tuo elenco di download. A ciò che ne fa si applica l’informativa sulla privacy del suo fornitore.

## 7. I tuoi diritti

- Le leggi sulla privacy ti danno diritti sui tuoi dati personali, come vederli, correggerli, eliminarli e trasferirli, oppure opporti al loro uso o alla loro vendita. Ne sono esempi il GDPR nell’Unione europea e nel Regno Unito, il CCPA in California, la LGPD in Brasile, la PIPL in Cina, l’APPI in Giappone, la PIPA in Corea del Sud e il DPDP Act in India.
- L’autore non ha dati su di te e non prende decisioni automatizzate che ti riguardano. Puoi vedere, modificare, copiare ed eliminare tutto da solo sul tuo Mac, senza chiedere a nessuno. Non vengono raccolti dati nemmeno dai minori.
- Per i dati conservati da un sito o servizio che hai usato, contatta quel sito o servizio. Puoi anche presentare un reclamo all’autorità per la protezione dei dati del luogo in cui vivi.

## 8. Eliminare i tuoi dati

1. Rimuovi gli account salvati in Opzioni → Accessi ai siti. Le loro password nel portachiavi vengono eliminate insieme.
2. Rimuovi l’estensione nella pagina delle estensioni del browser.
3. Esci dall’app ed eliminala, poi elimina la cartella FluxLocal.

I file che hai scaricato non vengono toccati.

## 9. GitHub e modifiche

- Se scarichi l’app da GitHub o scrivi lì al progetto, si applica l’informativa sulla privacy di GitHub. Ciò che pubblichi lì è pubblico, quindi non includere link privati o password.
- Se questa informativa cambia in modo rilevante, la nuova versione dell’app ti chiede di leggerla di nuovo. Se una traduzione differisce dal testo inglese, vale il testo inglese, salvo che la legge del luogo in cui vivi disponga altrimenti.

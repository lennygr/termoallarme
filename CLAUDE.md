# Regole per Claude

Ogni volta che si crea un .ipa definitivo da provare (compilazione riuscita su main e tutti i test superati):
- pubblicalo come file di una GitHub Release e dammi il link diretto;
- se la sessione gira sul mio PC Windows, scaricalo anche in %USERPROFILE%\Downloads, senza sovrascrivere né cancellare file già presenti: se esiste già un file con lo stesso nome, aggiungi il numero di build;
- se non hai accesso al mio PC, dimmelo e dammi solo il link.

Nota tecnica: il workflow `.github/workflows/build.yml` pubblica già da solo l'.ipa nella Release `build-<numero>`
(link diretto: `https://github.com/lennygr/termoallarme/releases/download/build-<numero>/TermoAllarme.ipa`).

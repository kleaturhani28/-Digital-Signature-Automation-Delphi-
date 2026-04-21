


## A. Introduzione ##

Il progetto nasce con l'obiettivo di realizzare un'applicazione backend in grado di gestire automaticamente un insieme di richieste di firma documentale relative a file PDF. Il sistema legge le richieste da un database, avvia il processo firma tramite un servizio esterno, monitora lo stato dei documenti, recupera il PDF finale completato e lo invia a un servizio di archiviazione. L'applicazione è stata progettata secondo i principi della Clean Architecture, in modo da separare il dominio applicativo dai dettagli infrastrutturali e rendere il sistema più estendibile e manutenibile.



## B. Obiettivi del progetto ##

 **B.1 Obiettivi Funzionali**

- leggere i job pendenti da database
- creare il documento di firma a partire da un PDF
- inviarlo al workflow di firma
- monitorarne lo stato
- recuperare il documento finale completato
- archiviarlo
- aggiornare stato e log

**B.2 Obiettivi Non Funzionali**

- separazione delle responsabilità
- estendibilità
- gestione errori
- retry configurabili
- compatibilità con SQLite o MSSQL



## C. Analisi dei requisiti ##

**C.1 Requisiti funzionali** 

Il sistema deve : 
- leggere i record presenti nella tabella `jobs`
- elaborare i job con stato `PENDING`
- creare un documento remoto di firma documentale
- associare il job locale a un identificativo remoto
- monitorare lo stato del documento remoto
- quando il documento è completato, scaricare il PDF finale
- inviare il file a un ArchiveService
- aggiornare lo stato del job
- salvare log operativi ed errori


**C.2 Requisiti di gestione errori** 

- incremento dei tentativi
- salvataggio dell’ultimo errore
- passaggio a `FAILED` quando il limite è superato
- possibilità di retry



## D. Analisi del flusso operativo ##

**Flusso corretto**

1. Il sistema legge i job `PENDING` e `PROCESSING`
2. Per ciascun job verifica il numero massimo di tentativi
3. Se il job è elaborabile, lo imposta in `PROCESSING`
4. Crea il documento di firma tramite Documenso
5. Salva l'identificativo esterno del documento
6. Nei cicli successivi controlla lo stato del documento remoto
7. Se il documento è completato, recupera il PDF finale
8. Invia il file all'ArchiveService
9. Aggiorna il job a `SIGNED`
10. In caso di errore aggiorna `attempts`, `last_error` e lo stato finale

Quindi un piccolo schema testuale può essere : 

`PENDING -> PROCESSING -> COMPLETED REMOTO -> DOWNLOAD PDF -> ARCHIVE -> SIGNED`




``
## E. Tecnologie scelte ##

- **Linguaggio**: Delphi
- **Architettura**: Clean Architecture
- **Database**: SQLite
- **Integrazione HTTP**: client REST
- **Servizio di firma**: Documenso
- **Logging**: tabella `jobs_log`


`Documenso` è stato scelto come servizio di firma per la realizzazione del progetto demo in quanto mette a disposizione API pubbliche e consente di simulare un'integrazione backend reale per la gestione di workflow documentali. La scelta è stata inoltre influenzata dalla disponibilità di un piano gratuito, adeguato per finalità dimostrative e di studio, pur con il limite di numero ridotto di documenti gestibili mensilmente. Per questo motivo, il servizio risulta idoneo come supporto a un progetto personale di natura sperimentale, anche se non rappresenta una soluzione completa per scenari produttivi ad alto volume.





## F. **PROGETTAZIONE** ##
   
***Gateway Documenso REST***

- `POST /envelope/create`
   Crea un documento caricando il PDF e il payload in multipart/form-data. Il payload include `type`, `title`, `externalId`, `recipients`, `meta` e altri campi opzionali.

- `GET /envelope/{envelopeId}`
   Recupera il documento e il suo stato corrente (`DRAFT`, `PENDING`, `COMPLETED`, `REJECTED`).


### F.1. USECASES###

***F.1.A. Loop su lista job di firma PDF***
 
 F.1.A.1   `In` :  job con stato `PENDING` o `PROCESSING`
 
 F.1.A.2   `Run` : 
 
   - se il job è `PENDING` e il limite tentativi non è raggiunto:
    - `status := PROCESSING`
    - crea il documento tramite `POST /envelope/create`
    - salva `envelopeId` e/o `externalId`
    - scrive log
- se il job è `PROCESSING`:
    - legge lo stato remoto con `GET /envelope/{envelopeId}`
    - se stato remoto = `COMPLETED`:
        - recupera il PDF finale
        - invia il file ad `ArchiveService`
        - `status := SIGNED`
        - `signed_at := Now`
    - se stato remoto = `REJECTED`:
        - aggiorna errore/tentativi
        - se ha ancora retry → può tornare `PENDING`
        - altrimenti `status := FAILED`
- se il limite tentativi è raggiunto:
    - `status := FAILED`
    - `WriteLog("Max attempts reached")`

 F.1.A.3    `Out` : jobs aggiornati
 
 
 
***F.2.B. Avvio firma*** 

F.2.B.1   `In` :  percorso PDF da firmare + dati destinatari/opzioni

F.2.B.2   `Run` : 
        `POST /envelope/create` con `multipart/form-data` (`payload` + `files`)
        

F.2.B.3    `Out` : 
     - `envelopeId` restituito da Documenso
     - eventuale `externalId` impostato dal sistema nel payload



***F.3.C. Recupero PDF firmato***

F.3.C. 1  `In` : `envelopeId`

F.3.C.2   `Run` : 
     -  GET `/envelope/{envelopeId}` per verificare lo stato remoto
     - se lo stato è `COMPLETED`, il sistema procede al recupero del PDF finale

F.3.C.3   `Out` : 
- stato del documento remoto
- PDF finale completato oppure errore/timeout



***F.4.D. ArchiveService***

F.4.D.1   `In` : PDF firmato + `envelopeId`

F.4.D.2   `Run`: 
     -  Filesystem
     -  REST : POST /archive (multipart file, jobId) -> {storedId, url}
       

F.4.D.3   `Out`: OK/errore



***F.5.E. WriteLog***

F.5.E.1  `In` : codice + messaggio + `job_id`

F.5.E.2  `Run` : inserisce riga in  `job_logs` con timestamp

F.5.E.3  `Out` : log aggiornato



***F.6.F. Limite tentativi***

F.6.F.1 `In` : `attempts`, `max_attempts`

F.6.F.2 `Run` : Result := (`max_attempts` > 0) and (`attempts` >= `max_attempts`)

F.6.F.3 `Out` : True/False





# 2. DATABASES (SQLite)#


Tabella **jobs** : 


| Campo        | Tipo (MSSQL)       | Descrizione                                 |
| ------------ | ------------------ | ------------------------------------------- |
| id           | INT IDENTITY PK    | identificativo univoco del job              |
| source_path  | NVARCHAR(400)      | Percorso/URL del PDF originale              |
| status       | NVARCHAR(20)       | PENDING \| PROCESSING \| SIGNED \| FAILED   |
| attempts     | INT                | Tentativi già effettuati                    |
| max_attempts | INT                | Tentativi max consentiti                    |
| external_id  | TEXT               | identificativo esterno/custom del documento |
| signed_path  | NVARCHAR(400) NULL | Percorso file firmato                       |
| last_error   | NVARCHAR(200) NULL | Ultimo messaggio di errore                  |
| created_at   | DATETIME           | Data/ora inserimento                        |
| signed_at    | DATETIME           | Data/ora completamento firma                |



Tabella **jobs_log** : 


| Campo   | Tipo (MSSQL)    | Descrizione          |
| ------- | --------------- | -------------------- |
| id      | INT IDENTITY PK | ID log               |
| job_id  | INT             | FK verso jobs.id     |
| level   | NVARCHAR(10)    | INFO/ERROR           |
| code    | NVARCHAR(50)    | Codice evento/errore |
| message | NVARCHAR(2000)  | Dettaglio messaggio  |
| ts      | DATETIME        | Timestamp            |

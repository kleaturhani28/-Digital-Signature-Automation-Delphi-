


1. **GESTIONE DEI REQUISITI**
 
Sistema per firmare digitalmente uno o più file PDF utilizzando un servizio di firma (da vedere : SignerService). Il sistema legge una tabella ***jobs*** in cui per ogni riga rappresenta un'operazione da eseguire. Per ogni job: avvia la firma PAdES (formato PDF), recupera il PDF firmato, quindi invia il risultato a un semplice ArchiveService (da rivedere) per completare il flusso.


2. **ANALISI DEI REQUISITI**
   
Applicazione console della Clean Architecture lato Backend. 
All'avvio, scorre i job con stato PENDING e li elabora in sequenza. 
Per ogni job: 

- Imposta lo stato PROCESSING per evitare duplicazioni.
- Esegue Firma PAdES tramite SignerService. (da rivedere il servizio di firma).
- Quando il PDF firmato è disponibile : 
      - Invia il file a ArchiveService (da rivedere il sistema di upload archive)
      - Aggiorna la riga a SIGNED e salva la data di esecuzione.
- In caso di errore : 
     -Incrementa i tentativi, registra un log dettagliato, e : 
         - se non ha superato il limite -> lo lascia pronto per retry
         - se ha raggiunto il limite -> lo segna FAILED.
           
Il numero massimo di retry è configurabile per job.



3. **PROGETTAZIONE**
   
"Gateway" del SignerService (esempio prima da vedere come funziona)

- Opzione REST 
  
  Endpoint -> POST (/sign/start) e GET (/sign/result/{jobid})
  Parametri -> PDF in base64 + opzioni firma, - 
  Risultato -> {jobId} , {status, pdfBase64}
  UseCase - > Avvia firma asincrona(POST), Scarica PDF firmato(GET)
  
  
# 1. USECASES #
### A. Loop su lista job di firma PDF ###
 
 A.1   In :  jobs con status = "PENDING"
 
 A.2   Run : 
 
   - Se limite tentativi NON raggiunto : 
     - status := PROCESSING
     - Firma PAdES tramite SignerService
       - (REST): POST /sign/start -> ottieni jobId esterno -> GET /sign/result/{jobId} finché status=SIGNED
     -  Se PDF firmato: 
        - ArchiveService
        - status := SIGNED
        - signed_at := Now
     -  Altrimenti : 
       - status := FAILED (o resta PENDING per retry)
       - WriteLog
     -  Se limite tentativi raggiunto : 
       - status := FAILED
       - WriteLog("Max attempts reached")

 A.3   Out : jobs aggiornati
 
### B. Avvio firma ###

B.1   In :  percorso PDF da firmare + opzioni/firmatari (se previsti)

B.2   Run : 
      - REST : POST /sign/start con PDF Base64 -> ricevi jobId esterno
        

B.3    Out : jobId esterno oppure percorso del PDF firmato (se sincrona)

### C. Recupero PDF firmato ###

C. 1  In : jobId esterno (solo per REST)

C.2   Run : 
     -  GET /sign/result/{jobId} finché pronto (oppure status PENDING/PROCESSING)

C.3   Out : PDF firmato (Base64) oppure errore/timeout

### D. ArchiveService ###

D.1   In : PDF firmato + jobId

D.2   Run : 
     -  Filesystem
     -  REST : POST /archive (multipart file, jobId) -> {storedId, url}
       

D.3   Out: OK/errore

### E. WriteLog ###

E.1  In : codice + messaggio + jobId

E.2  Run : inserisce riga in job_logs con timestamp

E.3  Out : log aggiornato

### F. Limite tentativi ### 

F.1 In : attempts, max_attempts

F.2 Run : Result := (max_attempts > 0) and (attempts >= max_attempts)

F.3 Out : True/False





# 2. DATABASES #

Posso usare sia MSSQL o SQLite


Tabella **jobs** : 


| Campo        | Tipo (MSSQL)       | Descrizione                               |
| ------------ | ------------------ | ----------------------------------------- |
| id           | INT IDENTITY PK    | identificativo univoco del job            |
| source_path  | NVARCHAR(400)      | Percorso/URL del PDF originale            |
| status       | NVARCHAR(20)       | PENDING \| PROCESSING \| SIGNED \| FAILED |
| attempts     | INT                | Tentativi già effettuati                  |
| max_attempts | INT                | Tentativi max consentiti                  |
| signed_path  | NVARCHAR(400) NULL | Percorso file firmato                     |
| last_error   | NVARCHAR(200) NULL | Ultimo messaggio di errore                |
| created_at   | DATETIME           | Data/ora inserimento                      |
| signed_at    | DATETIME           | Data/ora completamento firma              |



Tabella **jobs_log** : 


| Campo   | Tipo (MSSQL)    | Descrizione          |
| ------- | --------------- | -------------------- |
| id      | INT IDENTITY PK | ID log               |
| job_id  | INT             | FK verso jobs.id     |
| level   | NVARCHAR(10)    | INFO/ERROR           |
| code    | NVARCHAR(50)    | Codice evento/errore |
| message | NVARCHAR(2000)  | Dettaglio messaggio  |
| ts      | DATETIME        | Timestamp            |

---
id: sql2-ex-audit
title: Un trigger di audit delle giacenze
---
## Description
Crea una tabella `stock_log (product_id INTEGER, change INTEGER, reason TEXT)` e un trigger che, **dopo ogni aggiornamento di `stock` su `products` che lo cambia davvero**, registri una riga: l'id del prodotto, la differenza `nuovo − vecchio` e il motivo `'restock'` quando la giacenza è salita o `'sale'` quando è scesa. Gli aggiornamenti che cambiano altre colonne, o che impostano la stessa giacenza, non vanno registrati.

I controlli eseguono i propri aggiornamenti dopo il tuo script, poi leggono `stock_log`.

## Objective
Tenere una traccia di audit automatica con un trigger.

## Explanation
`AFTER UPDATE OF stock` scatta solo per gli aggiornamenti che impostano la colonna `stock`, e la clausola `WHEN` salta quelli che la lasciano invariata. Dentro il trigger, `OLD` e `NEW` danno la riga prima e dopo, quindi la variazione e la sua direzione vengono direttamente da lì — nessun codice dell'applicazione deve ricordarsi di scrivere il registro.

## Hints
1. `CREATE TRIGGER nome AFTER UPDATE OF stock ON products WHEN NEW.stock <> OLD.stock BEGIN … END;`
2. All'interno: `INSERT INTO stock_log VALUES (NEW.id, NEW.stock - OLD.stock, CASE … END);`
3. `CASE WHEN NEW.stock > OLD.stock THEN 'restock' ELSE 'sale' END`.

## Test names
- Le variazioni vengono registrate
- Contano solo le variazioni di giacenza

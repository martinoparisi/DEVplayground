---
id: my-ex-transfer
title: Ordini con chiavi esterne
---
## Description
Crea due tabelle InnoDB:

- `customers(id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(100) NOT NULL)`;
- `orders(id INT AUTO_INCREMENT PRIMARY KEY, customer_id INT NOT NULL, total DECIMAL(8,2) NOT NULL)` con una chiave esterna verso `customers(id)` che **propaga le cancellazioni**, e un indice chiamato `orders_customer` su `customer_id`.

Inserisci i clienti `Ada` e `Bob`, gli ordini `(Ada, 30.00)`, `(Ada, 12.50)`, `(Bob, 8.00)`. Poi, dentro una transazione, cancella Bob e conferma. Infine restituisci `name, orders, spent` per ogni cliente rimasto (`orders` = conteggio, `spent` = somma dei totali).

## Objective
Usare chiavi esterne con ON DELETE CASCADE, indici e transazioni.

## Explanation
Cancellare Bob si propaga al suo ordine, quindi restano solo i due ordini di Ada. La transazione rende atomica la cancellazione (con più istruzioni conterebbe ancora di più).

## Hints
1. Dichiara `FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE` in `orders`.
2. Aggiungi `INDEX orders_customer (customer_id)`.
3. `START TRANSACTION; DELETE …; COMMIT;` poi aggrega con un LEFT JOIN.

## Test names
- Clienti rimasti
- L'ordine di Bob è stato cancellato a cascata
- Indice e chiave esterna esistono

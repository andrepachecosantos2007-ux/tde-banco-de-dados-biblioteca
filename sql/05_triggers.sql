USE biblioteca_tde;
DELIMITER $$

/* Calcula a multa quando a data de devolução é preenchida. */
CREATE TRIGGER tg_multa_devolucao
BEFORE UPDATE ON emprestimo
FOR EACH ROW
BEGIN
    IF NEW.data_devolucao IS NOT NULL THEN
        SET NEW.multa = fn_calcular_multa(fn_dias_atraso(NEW.data_prevista, NEW.data_devolucao));
    ELSE
        SET NEW.multa = 0.00;
    END IF;
END$$
DELIMITER ;

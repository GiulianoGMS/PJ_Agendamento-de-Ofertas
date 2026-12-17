--======= Insert de Solicitacao/Agendamento

CREATE OR REPLACE PROCEDURE NAGP_AGENDA_INICIO_PROMO (psSeq NUMBER, psTipPromoc VARCHAR2, psNovaData DATE, psNovaHora VARCHAR2) IS

  psUsuarioLog   VARCHAR2(200);
  psDataCompleta DATE;
  psDataOrig     DATE;
  psExistePromo  NUMBER(10);
  psExisteAgend  NUMBER(10);

BEGIN
  
  SELECT NVL(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'), SYS_CONTEXT('USERENV','SESSION_USER'))
    INTO psUsuarioLog   -- Pega usuario para gravar o log
    FROM DUAL;
   
  SELECT TO_DATE(
         TO_CHAR(TRUNC(TO_DATE(psNovaData, 'DD/MM/YYYY')), 'DD/MM/YYYY')
         || ' ' || LPAD(psNovaHora, 2, '0') || ':00',
         'DD/MM/YYYY HH24:MI')
    INTO psDataCompleta -- Monta a data completa, 'alvo'
    FROM DUAL;
    
  --== Este bloco do IF checa se existe promocao apta ao update
  
  IF psTipPromoc = 'Tabloide' THEN
    
      SELECT COUNT(1), MAX(DTAINICIO)
        INTO psExistePromo, psDataOrig
        FROM MRL_PROMOCAO X
       WHERE X.SEQPROMOCAO = psSeq
         AND X.DTAFIM > TRUNC(SYSDATE) -- Nao vencida
         AND X.DTAFIM > psNovaData
         AND X.DTAINICIO >= psNovaData
         AND psNovaData >= TRUNC(SYSDATE)
         AND X.DTAINICIO > TRUNC(SYSDATE) -1;
         
  ELSIF psTipPromoc = 'Cartao Nagumo' THEN
        
      SELECT COUNT(1), MAX(DTAINICIO)
        INTO psExistePromo, psDataOrig
        FROM MFL_REGRAINCENTIVO Y
       WHERE Y.SEQREGRA = psSeq
         AND Y.DTAFIM > TRUNC(SYSDATE)
         AND Y.DTAFIM > psNovaData
         AND psNovaData >= TRUNC(SYSDATE)
         AND Y.DTAINICIO >= psNovaData
         AND Y.DTAINICIO > TRUNC(SYSDATE) -1;
         
  ELSIF psTipPromoc = 'Meu Nagumo' THEN
        
      SELECT COUNT(1), MAX(DTAINICIO)
        INTO psExistePromo, psDataOrig
        FROM MFL_PROMOCAOPDV Z
       WHERE Z.SEQPROMOCPDV = psSeq
         AND Z.DTAFIM > TRUNC(SYSDATE) -- Nao vencida
         AND Z.DTAFIM > psNovaData -- Nao vence antes da nova data
         AND psNovaData >= TRUNC(SYSDATE) -- Data atual maior ou igual a nova data
         AND Z.DTAINICIO >= psNovaData -- Inicio anterior maior que a nova data
         AND Z.DTAINICIO > TRUNC(SYSDATE) -1; -- Iniciou ao menos ante ontem, evita alt indevida
     
  END IF;
  
  IF psExistePromo > 0 THEN
    
  --== Se existe, trata e grava o agendamento
  
  SELECT COUNT(1) INTO psExisteAgend FROM NAGT_AGENDA_INICIO_PROMO A WHERE A.SEQ = psSeq AND A.TIPO_PROMOCAO = psTipPromoc AND A.STATUS IN ('P');
  
  IF psExisteAgend > 0 THEN -- Se ja existe, altera status para 'S' Substituido
    
     UPDATE NAGT_AGENDA_INICIO_PROMO A SET A.STATUS = 'S', A.USUARIO_ALT = psUsuarioLog, A.DTA_ALTERACAO = SYSDATE
      WHERE A.SEQ = psSeq AND A.TIPO_PROMOCAO = psTipPromoc AND A.STATUS IN ('P');
      
  END IF;
  
  --== Grava o agendamento
  
  INSERT INTO NAGT_AGENDA_INICIO_PROMO VALUES (psSeq, psTipPromoc, psUsuarioLog, NULL, SYSDATE, NULL, psNovaData, psNovaHora,
                                               psDataCompleta, psDataOrig, 'P' /* Status Pendente */, NULL, NULL);
                                               
  END IF;
            
  COMMIT;
  
END;                                   


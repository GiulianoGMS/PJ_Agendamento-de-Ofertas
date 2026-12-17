--======= Insert de Solicitacao/Agendamento

CREATE OR REPLACE PROCEDURE NAGP_AGENDA_INICIO_PROMO (psSeq NUMBER, psTipPromoc VARCHAR2, psNovaData DATE, psNovaHora VARCHAR2) IS

  psUsuarioLog   VARCHAR2(200);
  psDataCompleta DATE;
  psDataOrig     DATE;
  psExistePromo  NUMBER(10);
  psExisteAgend  NUMBER(10);
  vNovaData      DATE;

BEGIN
  
  SELECT NVL(SYS_CONTEXT('USERENV','CLIENT_IDENTIFIER'), SYS_CONTEXT('USERENV','SESSION_USER'))
    INTO psUsuarioLog   -- Pega usuario para gravar o log
    FROM DUAL;
      
  vNovaData      := TRUNC(psNovaData);
  psDataCompleta := vNovaData + TO_NUMBER(psNovaHora)/24;
    
  --== Este bloco do IF checa se existe promocao apta ao update
  IF psNovaHora BETWEEN 1 AND 24 THEN
  IF psTipPromoc = 'Tabloide' THEN
    
      SELECT COUNT(1), MAX(DTAINICIO)
        INTO psExistePromo, psDataOrig
        FROM MRL_PROMOCAO X
       WHERE X.SEQPROMOCAO = psSeq
         AND X.DTAFIM > TRUNC(SYSDATE) -- Nao vencida
         AND X.DTAFIM > vNovaData 
         AND X.DTAINICIO >= vNovaData 
         AND vNovaData  >= TRUNC(SYSDATE)
         AND X.DTAINICIO > TRUNC(SYSDATE) -1;
         
  ELSIF psTipPromoc = 'Cartao Nagumo' THEN
        
      SELECT COUNT(1), MAX(DTAINICIO)
        INTO psExistePromo, psDataOrig
        FROM MFL_REGRAINCENTIVO Y
       WHERE Y.SEQREGRA = psSeq
         AND Y.DTAFIM > TRUNC(SYSDATE)
         AND Y.DTAFIM > vNovaData 
         AND vNovaData  >= TRUNC(SYSDATE)
         AND Y.DTAINICIO >= vNovaData 
         AND Y.DTAINICIO > TRUNC(SYSDATE) -1;
         
  ELSIF psTipPromoc = 'Meu Nagumo' THEN
        
      SELECT COUNT(1), MAX(DTAINICIO)
        INTO psExistePromo, psDataOrig
        FROM MFL_PROMOCAOPDV Z
       WHERE Z.SEQPROMOCPDV = psSeq
         AND Z.DTAFIM > TRUNC(SYSDATE) -- Nao vencida
         AND Z.DTAFIM > vNovaData  -- Nao vence antes da nova data
         AND vNovaData  >= TRUNC(SYSDATE) -- Data atual maior ou igual a nova data
         AND Z.DTAINICIO >= vNovaData  -- Inicio anterior maior que a nova data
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
  
  INSERT INTO NAGT_AGENDA_INICIO_PROMO VALUES (psSeq, psTipPromoc, psUsuarioLog, NULL, SYSDATE, NULL, vNovaData, psNovaHora,
                                               psDataCompleta, psDataOrig, 'P' /* Status Pendente */, NULL, NULL);
                                               
  END IF;
  END IF;
            
  COMMIT;
  
END;                                 


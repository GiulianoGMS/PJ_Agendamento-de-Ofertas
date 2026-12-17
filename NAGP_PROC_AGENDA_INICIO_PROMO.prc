--======= Procedure de Processamento de Agendamentos

CREATE OR REPLACE PROCEDURE NAGP_PROC_AGENDA_INICIO_PROMO IS

  vMsgErro VARCHAR2(4000);
  vLin     NUMBER(10);

BEGIN

  FOR promo IN (
    SELECT *
      FROM NAGT_AGENDA_INICIO_PROMO A
     WHERE A.STATUS = 'P'
       AND A.DTA_HORA_ALVO <= SYSDATE
  )
  LOOP
  
    BEGIN
      --== Descobre para onde vai o UPDATE
      vLin := 0;
      IF promo.TIPO_PROMOCAO = 'Tabloide' THEN
        
        UPDATE MRL_PROMOCAO X
           SET X.DTAINICIO = promo.Nova_Data
         WHERE X.SEQPROMOCAO = promo.SEQ;
      vLin := SQL%ROWCOUNT;

      ELSIF promo.TIPO_PROMOCAO = 'Cartao Nagumo' THEN

        UPDATE MFL_REGRAINCENTIVO Y
           SET Y.DTAINICIO = promo.Nova_Data
         WHERE Y.SEQREGRA = promo.SEQ;
      vLin := SQL%ROWCOUNT;

      ELSIF promo.TIPO_PROMOCAO = 'Meu Nagumo' THEN

        UPDATE MFL_PROMOCAOPDV Z
           SET Z.DTAINICIO = promo.Nova_Data
         WHERE Z.SEQPROMOCPDV = promo.SEQ;
      vLin := SQL%ROWCOUNT;

      END IF;

      IF vLin > 0 THEN

        UPDATE NAGT_AGENDA_INICIO_PROMO A
           SET A.STATUS = 'A',
               A.DTA_PROCESSAMENTO = SYSDATE,
               A.USUARIO_ALT = 'AUTO'
         WHERE A.SEQ = promo.SEQ
           AND A.TIPO_PROMOCAO = promo.TIPO_PROMOCAO
           AND A.STATUS = 'P';

      ELSE

        UPDATE NAGT_AGENDA_INICIO_PROMO A
           SET A.STATUS = 'X',
               A.DTA_PROCESSAMENTO = SYSDATE,
               A.USUARIO_ALT = 'AUTO',
               A.MSG = 'Nenhum registro encontrado para atualizar.'
         WHERE A.SEQ = promo.SEQ
           AND A.TIPO_PROMOCAO = promo.TIPO_PROMOCAO
           AND A.STATUS = 'P';

      END IF;
      
      COMMIT;

    EXCEPTION
      WHEN OTHERS THEN
        vMsgErro := SQLERRM;
        ROLLBACK;

        UPDATE NAGT_AGENDA_INICIO_PROMO A
           SET A.STATUS = 'E',
               A.DTA_PROCESSAMENTO = SYSDATE,
               A.USUARIO_ALT = 'AUTO',
               A.MSG = vMsgErro
         WHERE A.SEQ = promo.SEQ
           AND A.TIPO_PROMOCAO = promo.TIPO_PROMOCAO
           AND A.STATUS = 'P';

           COMMIT;

    END;

  END LOOP;

END;

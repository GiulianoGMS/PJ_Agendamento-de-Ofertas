--======= Projeto Price - Agendamento de Entrada de Ofertas
--== Possiveis: 
--== Piso de Loja Normal - MRL_PROMOCAO
--== Cartao Nagumo - 
--== Meu Nagumo - 

--======= Tabela de Registro de Agendamentos

CREATE TABLE NAGT_AGENDA_INICIO_PROMO (
  SEQ                  NUMBER         NOT NULL,                  -- MRL_PROMOCAO.SEQPROMOCAO
  TIPO_PROMOCAO        VARCHAR2(100),                            -- Tipo da Promoc, Tabloide / Cartao Nagumo / Meu Nagumo
  USUARIO_SOLIC        VARCHAR2(100)  NOT NULL,                  -- quem agendou (log futuro)
  USUARIO_ALT          VARCHAR2(100),                            -- quem alterou/substituiu
  DTA_SOLICITACAO      DATE           DEFAULT SYSDATE NOT NULL,
  DTA_ALTERACAO        DATE,
  NOVA_DATA            DATE           NOT NULL,                  -- só data (TRUNC)
  NOVA_HORA            VARCHAR2(2)    NOT NULL,                  -- 'HH24'
  DTA_HORA_ALVO        DATE           NOT NULL,                  -- NOVA_DATA + NOVA_HORA
  DTA_INICIO_ORIGINAL  DATE           NOT NULL,                  -- DTAINICIO antes (log/reversão)
  STATUS               VARCHAR2(1)    DEFAULT 'P' NOT NULL,
  DTA_PROCESSAMENTO    DATE,                                     -- quando terminou
  MSG                  VARCHAR2(4000)
);


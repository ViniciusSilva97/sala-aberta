# Estado inicial

Implementado: Configure prazos independentes de chat e documentos em horas. Ao encerrar, a sala fixa o instante a partir do qual se contam esses prazos. As operações são locais e em memória.

Próximo incremento: Persistir salas, autenticar anfitrião e convidado e aplicar a política no acesso e na limpeza de mensagens e anexos. Depois, sinalização WebRTC e teste entre celular e computador.

O protótipo anterior e o escritório contábil possuem ciclos de desenvolvimento distintos.

O módulo Meeting controla o convite individual e o encerramento de cada sala em memória. Cada consulta valida a credencial atual. Próximo incremento: persistência e entrada web autenticada.

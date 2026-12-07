# Homologação parcial — 1.1.0-RC3

Data: 07/12/2026. Ambiente: Windows 11 Pro x64, build 26300, laboratório pessoal autorizado. Dados identificáveis e logs originais não acompanham este registro.

| Validação | Resultado | Limite |
| --- | --- | --- |
| SHA-256 e validação estática original | Aprovado | Não executa o BAT |
| GitHub Actions do desenvolvimento | Uma execução estática concluída com sucesso | Não é teste funcional |
| Manutenção completa | 7/7 etapas com código 0 | Um cenário em laboratório |
| HTTPS | 8/8 HTTP 200 | HTTP/1.1 sobre TCP |
| Validador automático FIX1 | 9/9 verificações aprovadas | Consultas isoladas, não instalação |
| Validador estático de fluxos | 52/52 aprovadas | Contratos de texto, não execução |
| Navegação e encerramento | Confirmados pelo operador | Navegação sem execução de todos os comandos |
| Cancelamento de atualização | Registrado em log | Outros cancelamentos não comprovados integralmente |
| Consulta PnPUtil | Código 0, teste isolado | Fluxo completo de drivers no BAT não comprovado |
| Guarda sem administrador | Presente no código | Teste real inconclusivo após bloqueio do Windows |
| Smart App Control | Ligado; bloqueio observado | Causa exata não comprovada |

Acentuação da saída nativa apresentou falha parcial. Instalações e atualizações reais, falhas simuladas, comparação das configurações de rede antes/depois e outros ambientes permanecem pendentes. A RC3 é candidata a lançamento, não versão estável. Não repetir operações modificadoras em equipamento pessoal para obter evidência.

## Reproduzir a análise estática

Em ambiente Windows autorizado, sob a política de execução aplicável, execute `TESTS/Validate-Source.ps1` e `TESTS/Test-AITTools-Fluxos-RC3.ps1`. Ambos analisam o código sem executar o BAT; o segundo gera um resumo local. Não desative proteções para executar testes. Os resultados reportados acima são do ambiente de desenvolvimento, não uma nova execução deste pacote.

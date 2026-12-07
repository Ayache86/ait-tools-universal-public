# Manual de utilização — RC3

## Preparação

Windows 10/11 pretendidos, PowerShell 5.1, administrador. Baixe o BAT pelo repositório público oficial, compare o hash, revise o código e feche programas antes de qualquer manutenção autorizada. Esta RC3 não tem assinatura digital e pode ser bloqueada pelo Smart App Control; não desative proteções. Prefira ambiente de laboratório para testes. Não é necessário instalar a suíte. WinGet e curl são opcionais conforme o módulo; não desative proteções para executar o arquivo.

## Menu principal

| Tecla | Ação |
| --- | --- |
| 1 | Universal Support Toolkit |
| 2 | Windows Maintenance |
| 3 | Abrir diretório de logs |
| 4 | System and Network Diagnostics |
| 0 | Sair |

### 1 — Toolkit

| Tecla | Ação |
| --- | --- |
| 1 | Inventário via SystemDiag |
| 2 | Após confirmação, instalar oito apps via WinGet: AnyDesk, Chrome, Drive, PDF24, VLC, WinRAR, Adobe Reader 64-bit e Firefox |
| 3 | Abrir aplicativos instalados |
| 4 | Listar atualizações e, após autorização, winget upgrade --all |
| 5 | Abrir Windows Update |
| 6 | Inventário e pnputil /enum-drivers; não pesquisa versões online automaticamente |
| 7 | Abrir Windows Update após confirmação; não aplica drivers automaticamente |
| 8 | Abrir página oficial Creative Cloud |
| 9 | Remoção manual via Configurações |
| 0 | Voltar |

### 2 — Maintenance

| Tecla | Ação |
| --- | --- |
| 1 | DISM ScanHealth + SFC VerifyOnly, sem reparo intencional |
| 2 | DISM RestoreHealth + SFC Scannow, com confirmação |
| 3 | Abrir cleanmgr interativo; escolha itens com atenção |
| 4 | Limpar arquivos avulsos do TEMP padrão com mais de sete dias, sem recursão, com confirmação |
| 5 | WinSAT formal (benchmark) com confirmação |
| 6 | IE4UINIT -ClearIconCache com confirmação |
| 7 | Abrir dfrgui (otimização manual) |
| 8 | Manutenção completa: SystemDiag, DISM/SFC, CHKDSK, TEMP, Pending, SystemDiag; confirmação única |
| 9 | CHKDSK /scan se NTFS, sem agendar reparo offline |
| A | Indicadores comuns de reinício pendente |
| 0 | Voltar |

### 4 — Diagnostics

| Tecla | Ação |
| --- | --- |
| 1 | Sistema, placa-mãe, SO, CPU, RAM, top 15 processos por memória, discos, volumes e GPU |
| 2 | Adaptadores, MTU, DNS configurado, contadores, checksum, RSC, gateways, estado UDP global e pings |
| 3 | curl HTTP/1.1 em IPv4 e IPv6 para Facebook, LinkedIn, Google, YouTube; DNS, TCP, TLS, TTFB, total, status |
| 4 | Executar 1 + 2 + 3 |
| 5 | Abrir log da sessão |
| 0 | Voltar |

## Fluxo recomendado de diagnóstico

1. Execute 4 → 4 e preserve o log original em local privado.
2. Verifique 2 → 1 (integridade). Apenas se houver necessidade, autorização e ambiente apropriado, avalie 2 → 8 após salvar o trabalho; a investigação de QUIC pode continuar separadamente.
3. Execute 4 → 4 novamente, em condições semelhantes, e revise diferenças e códigos de saída. Reinicie manualmente se necessário.
4. Valide páginas e vídeos. Não conclua que o problema de QUIC foi corrigido só porque os testes TCP passaram.

## Logs e falhas

Caminho: `%ProgramData%\AIT-Tools\Universal\Logs`. Saída dos comandos é redirecionada para o log, portanto a tela pode ficar sem atualizações durante operações longas. Use outra janela para acompanhar o arquivo. Um código de saída zero não garante sucesso de todas as subconsultas PowerShell (algumas permitem continuar em caso de erro). Leia a saída integral; códigos diferentes de zero não implicam sempre falha irrecuperável. Não interrompa DISM/SFC sem necessidade. Não compartilhe logs brutos publicamente.

A manutenção completa não mede QUIC, não instala drivers, não altera o registro de rede e não reinicia automaticamente. Consulte `SECURITY.md` para riscos.

## Indicadores da RC3

O progresso geral conta etapas encerradas. DISM, SFC e CHKDSK mostram as mensagens e percentuais nativos quando emitidos. TEMP conta arquivos elegíveis processados; HTTPS conta tentativas encerradas. Inventário, consultas e ferramentas sem progresso nativo exibem início/fim ou andamento por etapa, sem estimar duração. A saída pode chegar em blocos.

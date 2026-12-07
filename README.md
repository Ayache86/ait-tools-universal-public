# AIT-Tools Suite — Universal Edition

Automação de suporte técnico, manutenção e diagnóstico para Windows, independente de fabricante.

**Autor:** Bruno Ayache · AYACHE ECOSYSTEM  
**Versão:** 1.1.0-RC3 · CLI · pré-lançamento para testes  
**Licença:** [MIT](LICENSE)

> Esta versão é experimental, sem assinatura digital de código e parcialmente homologada. Não é uma versão estável. Não use em produção sem avaliação e autorização. Se o Windows bloquear o arquivo, não desative proteções para executá-lo; reporte o ocorrido.

## Funcionalidades

| Módulo | Finalidade |
| --- | --- |
| Universal Support Toolkit | Inventário, instalação/atualização via WinGet com confirmação e acesso assistido a interfaces do Windows |
| Windows Maintenance | DISM, SFC, CHKDSK online, limpeza conservadora de temporários e ferramentas assistidas |
| System and Network Diagnostics | Hardware, processos, discos, adaptadores, DNS, MTU, ping e testes HTTPS IPv4/IPv6 |
| Logs | Registro local de procedimentos e resultados |

## Download e utilização

Use a aba [Releases](https://github.com/Ayache86/ait-tools-universal-public/releases) do repositório público quando a pré-release estiver disponibilizada. Prefira o pacote ZIP acompanhado da licença e do manifesto SHA-256. O arquivo BAT é também disponibilizado no diretório RELEASES deste repositório.

1. Revise o código em `SRC/` e as orientações de [segurança](SECURITY.md).
2. Verifique a integridade do BAT usando `Get-FileHash -Algorithm SHA256 -LiteralPath .\AIT-Tools_Suite_Universal_V1_1_RC3.bat` na pasta em que ele estiver e compare com `SHA256SUMS.txt`.
3. Utilize apenas em ambiente autorizado, com arquivos importantes salvos. O BAT requer privilégios administrativos. Se uma proteção impedir sua execução, interrompa o teste.
4. Diagnóstico geral: menu 4 → 4; logs: menu 3. A manutenção completa (2 → 8) executa operações reais e exige confirmação. Não é necessária para testar a navegação ou coletar diagnóstico.

Requisitos pretendidos: Windows 10/11, Windows PowerShell 5.1 e ferramentas nativas disponíveis. WinGet e curl são necessários para módulos específicos. Não há homologação completa em Windows 10 ou todas as arquiteturas.

## Testes e limitações

Em um ambiente Windows 11 Pro x64 de laboratório pessoal: manutenção completa 7/7 etapas encerradas com código zero; oito requisições HTTPS retornaram HTTP 200; 9/9 verificações automáticas de consulta/integridade e 52/52 verificações estáticas de fluxo aprovadas. CI estático da RC3 aprovado. A navegação foi confirmada pelo operador. Esses resultados não equivalem à homologação funcional universal.

Instalação e atualização efetiva de aplicativos, falhas simuladas, compatibilidade adicional e bloqueio real sem administrador ainda exigem validação. Houve bloqueio do Windows associado ao Smart App Control em tentativa de execução sem elevação; causa exata não comprovada. Acentuação da saída nativa e progresso geral de rede precisam de melhorias. HTTPS utiliza HTTP/1.1 sobre TCP, não testa QUIC/HTTP/3. O projeto não contém interface gráfica nesta versão.

## Feedback e documentação

- [Manual](DOCS/MANUAL.md) · [Arquitetura](DOCS/ARQUITETURA.md) · [Homologação](TESTS/RESULTADOS-RC3.md) · [Roadmap](ROADMAP.md)
- [GitHub Issues](https://github.com/Ayache86/ait-tools-universal-public/issues): erros, sugestões e compatibilidade. Nunca envie logs brutos, nomes de usuário, IPs, tokens ou informações corporativas.
- Vulnerabilidades: use comunicação privada, conforme [SECURITY.md](SECURITY.md).

O código e a documentação desta edição pública são disponibilizados sob licença MIT. Aplicativos de terceiros obtidos por WinGet continuam sujeitos às próprias licenças e políticas. A edição pública não inclui as edições Corporate e macOS nem o histórico privado de desenvolvimento.

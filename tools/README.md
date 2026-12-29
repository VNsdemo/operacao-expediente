# Ferramentas locais

O script unity.ps1 chama o Editor em modo batch e não depende de plug-ins externos.

- bootstrap executa ProjectBootstrap e cria os assets iniciais de URP e a cena Factory.
- test executa os testes EditMode e valida o XML de resultados.
- build gera uma aplicação Windows x64 em Builds/Windows.

UNITY_EDITOR pode apontar para uma instalação não padrão. A versão esperada do Editor está em ProjectSettings/ProjectVersion.txt.

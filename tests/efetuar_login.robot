*** Settings ***
Resource   ../resources/settings/settings.robot
Resource   ../resources/keywords/basics_keywords.robot

Test Setup       Abrir o site e validar o titulo
Test Teardown    Fechar o navegador


*** Test Cases ***
Abrir o site, verificar se estou logado e fazer login caso não esteja
    Validar se estou logado
    Fechar o navegador

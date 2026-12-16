*** Settings ***
Resource   ../resources/settings/settings.robot
Resource   ../resources/keywords/basics_keywords.robot


*** Test Cases ***
Abrir o site, verificar se estou logado e fazer login caso não esteja
    Abrir o site e validar o titulo
    Validar se estou logado
    Fechar o navegador
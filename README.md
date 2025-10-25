# README

# Rails Film Catalog

Uma aplicação web moderna para catalogar e gerenciar sua coleção de filmes desenvolvida em Ruby on Rails.

## Funcionalidades

### Gerenciamento de Filmes
- **CRUD Completo** de filmes com upload de posters
- **Informações detalhadas**: título, sinopse, ano, duração, diretor
- **Sistema de categorias** múltiplas por filme

### Sistema de Categorização
- **Categorias dinâmicas** criadas automaticamente
- **Filtros inteligentes** por categoria
- **Associação múltipla** de categorias por filme

### Sistema de Comentários
- **Comentários públicos** com usuários logados ou anônimos
- **Interface responsiva** e moderna

### Importação em Massa
- **Upload via CSV** com processamento em background (Sidekiq)
- **Notificações por e-mail** ao concluir importação
- **Acompanhamento em tempo real** do progresso

### Autenticação
- **Sistema seguro** com Devise
- **Controle de acesso** para ações administrativas

## Tecnologias Utilizadas

- **Backend**: Ruby on Rails 7+
- **Frontend**: Bootstrap 5, HTML5, CSS3
- **Database**: PostgreSQL
- **Job Processing**: Sidekiq + Redis
- **File Upload**: Active Storage
- **Authentication**: Devise
- **Pagination**: will_paginate

## Pré-requisitos

- Ruby 3.0+
- Rails 7.0+
- PostgreSQL
- Redis
- Node.js

## Instalação

### 1. Clone o repositório
```bash
git clone https://github.com/seu-usuario/rails-film-catalog.git
cd rails-film-catalog
````
### 2. Instale as dependencias
```bash
bundle install
yarn install
```
### 3. Configure o banco de dados
```bash
rails db:create
rails db:migrate
rails db:seed
```
### 4. Configure o Redis
```bash
sudo apt-get install redis-server
redis-server
```
### 5. Variáveis de ambiente
```text
DATABASE_URL=postgresql://localhost/rails_film_catalog_development
REDIS_URL=redis://localhost:6379/0
```

#### Executando a Aplicação
```bash
rails server
bundle exec sidekiq
redis-server
```

#### Importação de CSV

##### Formato do Arquivo CSV
```csv
title,synopsis,release_year,duration,director,categories
Matrix,"Um hacker descobre realidade",1999,136,Lana Wachowski,"Ficcao Cientifica,Acão"
Clube da Luta,"Clube de luta underground",1999,139,David Fincher,"Drama"
```

##### Colunas Obrigatórias
- title
- synopsis
- release_year (1888-ano atual)
- duration
- director
- categories (lista de categorias separadas por vírgula)

#### Testando

##### Testes Unitários
```bash
rails test
```

##### Linting
```bash
bundle exec rubocop
```

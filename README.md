# 🐾 NomadAnimal

<div align="center">

<img src="public/images/animal_nomad_3.jpg" alt="NomadAnimal - Sistema de Gestão para Petshops" width="700">

**Sistema Completo de Gestão para Petshops**

[![Ruby](https://img.shields.io/badge/Ruby-3.3+-CC342D?style=for-the-badge&logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Rails](https://img.shields.io/badge/Rails-8.1-CC0000?style=for-the-badge&logo=rubyonrails&logoColor=white)](https://rubyonrails.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16+-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-3.x-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![License: MIT](https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge)](LICENSE)

[Sobre](#-sobre-o-projeto) •
[Funcionalidades](#-funcionalidades) •
[Tecnologias](#-tecnologias) •
[Arquitetura](#-arquitetura) •
[Instalação](#-instalação) •
[Uso](#-como-usar) •
[Testes](#-testes) •
[Contribuindo](#-contribuindo)

</div>

---

## 📖 Sobre o Projeto

O **NomadAnimal** é um sistema web completo e moderno para gestão de petshops, construído com **Ruby on Rails 8.1**. A plataforma centraliza todas as operações do dia a dia de um petshop em uma única solução: clientes, pets, agendamentos de serviços, controle de estoque, vendas e relatórios gerenciais.

O sistema foi projetado com foco em **segurança**, **escalabilidade** e **separação de responsabilidades**, seguindo as melhores práticas do ecossistema Rails:

- ✅ Autenticação nativa com BCrypt (sem dependência de Devise)
- ✅ Autorização granular com Pundit (RBAC - Controle de Acesso Baseado em Papéis)
- ✅ Interface responsiva com Tailwind CSS e interatividade com Stimulus (Hotwire)
- ✅ Service Objects para encapsulamento de regras de negócio
- ✅ Cobertura de testes com RSpec

---

---

## ✨ Funcionalidades

### 🔐 Autenticação e Segurança

- Login e logout com sessões seguras (BCrypt)
- Confirmação de e-mail por token
- Recuperação de senha
- Bloqueio automático de conta após consecutivas tentativas inválidas
- Controle de acesso por perfil (RBAC) via **Pundit**
- Rastreamento de sessões por IP e User Agent

### 👥 Gestão de Usuários

| Perfil                  | Acesso                                                                            |
| ----------------------- | --------------------------------------------------------------------------------- |
| **Administrador**       | Acesso total ao sistema, incluindo gestão de usuários, relatórios e configurações |
| **Funcionário (Staff)** | Agenda própria, atendimentos, vendas e registro de prontuários                    |
| **Cliente (Portal)**    | Cadastro de pets, agendamentos e histórico de compras                             |

- CRUD completo de usuários (exclusivo do Admin)
- Ativação e desativação de contas
- Atribuição de expertise por serviço (ex: um funcionário é veterinário ou banhista)

### 🐕 Gestão de Pets

- Cadastro completo: nome, espécie, raça, sexo, data de nascimento, peso e observações
- Upload de foto via Active Storage
- Histórico médico detalhado por pet
- Sistema de solicitação de alteração de dados pelo cliente (requer aprovação do admin)
- Associação direta com agendamentos

### 📅 Sistema de Agendamentos

- Agendamento online de serviços pelos clientes
- Validação de conflitos de horário por profissional
- Auto-atribuição de profissional disponível com a expertise necessária
- **Ciclo de vida completo do agendamento:**

  ```
  Agendado → Confirmado → Em Andamento → Concluído
                    ↓
                Cancelado
  ```

- Filtros por data, status e profissional
- Dashboard diferenciado por perfil (Admin vê tudo; Staff vê sua agenda)

### ✂️ Gestão de Serviços

- Cadastro de serviços com nome, tipo, preço e duração (em minutos)
- Vinculação de profissionais habilitados a cada serviço
- Ativação e desativação de serviços
- Estatísticas de uso por serviço

### 📦 Controle de Estoque

- CRUD completo de produtos com categorias
- SKU único por produto
- Controle de estoque em tempo real
- **Alertas automáticos** quando o estoque atinge o nível mínimo configurado
- Ajuste manual de estoque (entrada/saída) com registro de histórico
- Baixa automática de estoque ao fechar uma venda

### 💰 Sistema de Vendas

- Vendas avulsas de produtos ou atreladas a um agendamento de serviço
- Suporte a múltiplos itens por venda (produtos e/ou serviços)
- Múltiplos métodos de pagamento (dinheiro, cartão, PIX, etc.)
- Cancelamento de venda com **devolução automática** ao estoque
- Registro de transações financeiras por venda
- Histórico completo de vendas com status

### 📊 Relatórios Gerenciais (Admin)

- **Dashboard** com KPIs: faturamento, agendamentos do dia, alertas de estoque
- Relatório de agendamentos por período e status
- Relatório financeiro (receitas e despesas)
- Relatório de vendas com detalhamento por produto

### 📬 Notificações e Mailers

- Envio de e-mails de confirmação de cadastro
- Notificações de agendamento
- Recuperação de senha por e-mail

---

---

## 🛠️ Algumas Views

### - Home

## <img src="public/images/home_index.png" alt="home index">

---

### - Admin Dashboard

## <img src="public/images/admin_dashboard.png" alt="admin dashboard">

---

### - Cliente Dashboard

## <img src="public/images/cliente_dashboard.png" alt="Client dashboard">

---

## 🛠️ Tecnologias

### Backend

| Tecnologia                  | Versão | Finalidade                          |
| --------------------------- | ------ | ----------------------------------- |
| **Ruby**                    | 3.3+   | Linguagem principal                 |
| **Ruby on Rails**           | 8.1    | Framework web                       |
| **PostgreSQL**              | 16+    | Banco de dados relacional           |
| **BCrypt**                  | 3.1+   | Hashing seguro de senhas            |
| **Pundit**                  | —      | Autorização e políticas de acesso   |
| **Kaminari**                | —      | Paginação                           |
| **Money-Rails**             | —      | Formatação e cálculo monetário      |
| **CPF/CNPJ**                | —      | Validação de documentos brasileiros |
| **Active Storage**          | Nativo | Upload e gestão de arquivos         |
| **Solid Cache/Queue/Cable** | Nativo | Cache, filas e WebSockets com DB    |

### Frontend

| Tecnologia             | Finalidade                                 |
| ---------------------- | ------------------------------------------ |
| **Tailwind CSS** 3.x   | Estilização responsiva e utilitária        |
| **Stimulus** (Hotwire) | Comportamentos JavaScript no front-end     |
| **Turbo** (Hotwire)    | Navegação SPA-like sem escrever JavaScript |
| **Propshaft**          | Pipeline de assets moderno                 |

### Qualidade e Testes

| Ferramenta              | Finalidade                                  |
| ----------------------- | ------------------------------------------- |
| **RSpec**               | Framework de testes (unitários, integração) |
| **FactoryBot**          | Fábricas de dados para testes               |
| **Faker**               | Geração de dados falsos nos testes          |
| **Pundit-Matchers**     | Matchers RSpec para políticas Pundit        |
| **Capybara + Selenium** | Testes de sistema (end-to-end)              |
| **RuboCop**             | Análise estática e estilo de código         |
| **Brakeman**            | Análise de vulnerabilidades de segurança    |

---

## 🏗️ Arquitetura

O projeto segue os princípios **Convention over Configuration**, **Fat Models, Skinny Controllers** e **Separation of Concerns**.

### Estrutura de Diretórios

```
NomadAnimal/
├── app/
│   ├── controllers/
│   │   ├── admin/          # 👑 Namespace Admin (gestão completa)
│   │   ├── staff/          # 👔 Namespace Staff (operações do funcionário)
│   │   ├── portal/         # 👤 Namespace Portal (área do cliente)
│   │   └── ...             # Controllers compartilhados
│   ├── models/             # Regras de negócio, validações e associações
│   ├── policies/           # Políticas de autorização (Pundit)
│   ├── services/           # Service Objects (fluxos de negócio complexos)
│   ├── mailers/            # Envio de e-mails
│   ├── views/              # Templates ERB (Turbo Frames)
│   └── javascript/         # Controllers Stimulus
├── db/
│   ├── migrate/            # Migrações do banco de dados
│   ├── schema.rb           # Estado atual do schema
│   └── seeds.rb            # Dados iniciais de exemplo
└── spec/                   # Suíte de testes RSpec
```

### Diagrama de Entidades (ER Simplificado)

```
users ──────────────── sessions
  │                    (rastreio de login)
  │
  ├──── customers ──── pets ──── medical_records
  │     (perfil)        │         (prontuários)
  │                     │
  │                     └──── pet_change_requests
  │                           (solicitações de edição)
  │
  ├──── service_expertises ──── services
  │     (habilidades do staff)   (serviços do petshop)
  │
  └──── appointments ──── sales ──── sale_items
        (agendamentos)    (vendas)      │
                             │          ├── product (polimórfico)
                             │          └── service (polimórfico)
                             │
                          financial_transactions
                          (pagamentos)

products ──── categories
  │           (categorias)
  │
  └──── stock_movements
        (histórico de estoque)
```

### Papéis e Permissões (RBAC)

```
Admin      → Acesso irrestrito (admin/*)
Staff      → Área operacional (staff/*, appointments, sales)
Customer   → Portal do cliente (portal/*)
```

---

## 🚀 Instalação

### Pré-requisitos

Certifique-se de ter instalado em sua máquina:

- [Ruby](https://www.ruby-lang.org/) `>= 3.3`
- [Rails](https://rubyonrails.org/) `>= 8.1`
- [PostgreSQL](https://www.postgresql.org/) `>= 16`
- [Node.js](https://nodejs.org/) `>= 18` e [Yarn](https://yarnpkg.com/)

```bash
# Verifique as versões
ruby -v
rails -v
psql --version
node -v
yarn -v
```

### Passo a Passo

**1. Clone o repositório**

```bash
git clone https://github.com/VulcanoBRr/NomadAnimal.git
cd NomadAnimal
```

**2. Instale as dependências Ruby e JavaScript**

```bash
bundle install
yarn install
```

**3. Configure as variáveis de ambiente**

Crie o arquivo `.env` na raiz do projeto copiando o exemplo:

```bash
cp .env.example .env
```

Edite o `.env` com suas credenciais:

```env
# Banco de Dados
DB_HOST=localhost
DB_USERNAME=seu_usuario_postgres
DB_PASSWORD=sua_senha_postgres

# E-mail (desenvolvimento usa letter_opener)
MAILER_FROM=noreply@nomadanimal.com
```

**4. Configure e crie o banco de dados**

```bash
# Revise config/database.yml se necessário
rails db:create
```

**5. Execute as migrations**

```bash
rails db:migrate
```

**6. Popule o banco com dados iniciais de exemplo**

```bash
rails db:seed
```

> O seed cria usuários, clientes, pets, serviços, produtos, agendamentos e vendas de exemplo para você explorar imediatamente o sistema.

**7. Inicie o servidor de desenvolvimento**

```bash
# Inicia Rails + Tailwind CSS em paralelo
bin/dev
```

**8. Acesse o sistema**

Abra o navegador em: **[http://localhost:3000](http://localhost:3000)**

---

### 🔑 Credenciais de Acesso (após o seed)

| Perfil                  | E-mail                        | Senha         |
| ----------------------- | ----------------------------- | ------------- |
| **Administrador**       | `admin@nomadeanimal.com`      | `password123` |
| **Veterinária**         | `ana.vet@nomadeanimal.com`    | `password123` |
| **Funcionário (Banho)** | `joao.banho@nomadeanimal.com` | `password123` |

> ⚠️ **Atenção:** Altere as senhas padrão imediatamente em ambientes de produção.

---

## 🖥️ Como Usar

### Área Administrativa (`/admin`)

Acesse com o perfil **Administrador** e gerencie:

| Seção            | Funcionalidade                                                     |
| ---------------- | ------------------------------------------------------------------ |
| **Dashboard**    | KPIs em tempo real, agendamentos do dia, alertas de estoque        |
| **Usuários**     | CRUD completo, ativação/desativação de contas, atribuição de roles |
| **Clientes**     | Cadastro e histórico de clientes                                   |
| **Pets**         | Gerenciamento de pets e aprovação de solicitações de alteração     |
| **Serviços**     | Cadastro de serviços, preços e vinculação de profissionais         |
| **Produtos**     | Catálogo de produtos, estoque e categorias                         |
| **Agendamentos** | Visão geral da agenda de todos os funcionários                     |
| **Vendas**       | Histórico de todas as transações                                   |
| **Relatórios**   | Relatórios financeiros, de vendas e de agendamentos                |

### Área do Funcionário (`/staff`)

Acesse com o perfil **Staff**:

- Visualizar a **própria agenda** do dia/semana
- Confirmar, iniciar e concluir atendimentos
- Adicionar **prontuários médicos** aos pets atendidos
- Registrar e gerenciar **vendas**

### Portal do Cliente (`/portal`)

Acesse com o perfil **Cliente**:

- Cadastrar e gerenciar seus **pets**
- **Agendar serviços** escolhendo data, horário e serviço desejado
- Ver o **histórico de agendamentos**
- Comprar produtos da loja

---

## 🧪 Testes

O projeto usa **RSpec** como framework de testes. Para executar a suíte completa:

```bash
# Todos os testes
bundle exec rspec

# Apenas testes de models
bundle exec rspec spec/models/

# Apenas testes de policies
bundle exec rspec spec/policies/

# Com formatação visual detalhada
bundle exec rspec --format documentation
```

Para análise estática de código:

```bash
# Estilo e boas práticas
bundle exec rubocop

# Vulnerabilidades de segurança
bundle exec brakeman
```

---

## 🗄️ Schema do Banco de Dados

### Tabelas Principais

| Tabela                   | Descrição                                             |
| ------------------------ | ----------------------------------------------------- |
| `users`                  | Usuários do sistema (admin, staff)                    |
| `customers`              | Perfil dos clientes com dados de contato e endereço   |
| `pets`                   | Pets cadastrados pelos clientes                       |
| `medical_records`        | Prontuário médico/histórico de atendimento dos pets   |
| `pet_change_requests`    | Solicitações de edição de pet pelo cliente            |
| `services`               | Serviços oferecidos pelo petshop                      |
| `service_expertises`     | Relaciona funcionários aos serviços que dominam       |
| `appointments`           | Agendamentos de serviços                              |
| `products`               | Produtos à venda                                      |
| `categories`             | Categorias de produtos                                |
| `stock_movements`        | Histórico de entradas e saídas do estoque             |
| `sales`                  | Vendas realizadas                                     |
| `sale_items`             | Itens de cada venda (polimórfico: produto ou serviço) |
| `financial_transactions` | Transações de pagamento vinculadas às vendas          |
| `sessions`               | Sessões ativas dos usuários                           |

---

## 🤝 Contribuindo

Contribuições são bem-vindas! Siga os passos abaixo:

1. **Faça um fork** do repositório
2. **Crie uma branch** para sua feature ou correção:
   ```bash
   git checkout -b feature/minha-nova-funcionalidade
   ```
3. **Escreva testes** para o que foi desenvolvido
4. **Garanta que os testes passam**:
   ```bash
   bundle exec rspec
   bundle exec rubocop
   ```
5. **Faça commit** com uma mensagem descritiva:
   ```bash
   git commit -m "feat: adiciona filtro de agendamentos por período"
   ```
6. **Abra um Pull Request** explicando as mudanças

### Guia de Estilo

- Siga as convenções do [Ruby Style Guide](https://rubystyle.guide/)
- Todos os métodos devem ter no máximo 15 linhas
- Lógica de negócio via Service Objects, nunca em controllers ou views
- Comentários e mensagens de commit de preferência em português

---

## 🐛 Reportando Problemas

Encontrou um bug ou tem uma sugestão?

- 🐛 [Abra uma Issue](https://github.com/seu-usuario/NomadAnimal/issues/new?template=bug_report.md)
- 💡 [Sugira uma Feature](https://github.com/seu-usuario/NomadAnimal/issues/new?template=feature_request.md)
- 💬 [Discussões](https://github.com/seu-usuario/NomadAnimal/discussions)

---

## 📝 Licença

Este projeto está licenciado sob a **Licença MIT**. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

---

## 👨‍💻 Autor

**VulcanoBR**

[![GitHub](https://img.shields.io/badge/GitHub-@seu--usuario-181717?style=flat&logo=github)](https://github.com/seu-usuario)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-seu--perfil-0A66C2?style=flat&logo=linkedin)](https://linkedin.com/in/seu-perfil)

---

<div align="center">

Feito com ❤️ e ☕ usando Ruby on Rails

⭐ **Se este projeto foi útil, deixe uma estrela!**

</div>

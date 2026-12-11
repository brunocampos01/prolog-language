# Logical Paradigm (declarative)
![License](https://img.shields.io/badge/Code%20License-MIT-blue.svg)

A programação lógica se baseia em 3 princípios:
 * linguagem formal para representação de conhecimento
 * regras de inferência para manipulação de conhecimento
 * estratégia de busca para controle de inferências

# Prolog Language

<img src="img/sistema_prolog.png" />
 <p> - Interface: permite que o usuário entre com premissas codificadas em
uma linguagem lógica e faça consultas para extrair conclusões destas
premissas</p>
<p> - Motor de inferência: atualiza a base de conhecimento com
premissas fornecidas pelo usuário e faz inferências para extrair
informações implícitas.</p>
<p> - Base de conhecimento: armazena fatos e regras, fornecidas pelo usuário.</p>
 Ex)

**FACTS**

`progenitor(boris, jane).`<br/>
`progenitor(boris, marcia).`<br/>
`progenitor(adelia, jane).`<br/>
`progenitor(jane, tiago).`<br/>
 

**RULES**

`avo(X,Z) :- progenitor(X,Y), progenitor(Y,Z).`<br/>

<img src="img/exemplo_sintaxe.png" />

### Installation
Linux (Ubuntu/Debian):
```sh
sudo apt-get install software-properties-common
sudo apt-add-repository ppa:swi-prolog/stable
sudo apt-get update
sudo apt-get install swi-prolog
```

Windows: `winget install SWI-Prolog.SWI-Prolog` &nbsp;|&nbsp; macOS: `brew install swi-prolog`

### Usage
```sh
cd exercícios
swipl exercicio_coloracao_mapas.pl
?- coloracao(A, B, C, D, E).
```

LOGO turtle (`exercícios/image_classification`), run from that folder:
```sh
swipl testes.pl                                  # draws and saves to desenhos.pl
swipl -q -f db2svg.pl -t halt > desenhos.svg     # converts desenhos.pl to SVG
```

### Structure
- `aulas/`: slides, handout and SWI-Prolog manual
- `exercícios/`: exercises (map coloring, binary numbers, curriculum graph, LOGO grammar)

---

#### References
- [Prolog Documentation](https://www.swi-prolog.org/)

---

<p  align="left">
	<br/>
	<a href="mailto:brunocampos01@gmail.com" target="_blank"><img src="https://github.com/brunocampos01/brunocampos01/blob/main/images/email.png" width="30">
	</a>
	<a href="https://stackoverflow.com/users/8329698/bruno-campos" target="_blank"><img src="https://github.com/brunocampos01/brunocampos01/blob/main/images/stackoverflow.png" width="30">
	</a>
	<a href="https://www.linkedin.com/in/brunocampos01" target="_blank"><img src="https://github.com/brunocampos01/brunocampos01/blob/main/images/linkedin.png" width="30">
	</a>
	<a href="https://github.com/brunocampos01" target="_blank"><img src="https://github.com/brunocampos01/brunocampos01/blob/main/images/github.png" width="30"></a>
	<a href="https://medium.com/@brunocampos01" target="_blank"><img src="https://github.com/brunocampos01/brunocampos01/blob/main/images/medium.png" width="30">
	</a>
    <br/>
</p>

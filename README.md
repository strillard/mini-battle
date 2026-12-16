# Mini-Battle

Petit jeu ou deux équipes d'unités placées au préalable s'affrontent automatiquement jusqu'à ce qu'il n'en reste plus qu'une.

## Structure

Deux projets exécutables sont présents dans ce projet :
	* Le Signaling Server, permettant la création de la connexion en P2P, `signaling_server`
	* Le lobby du jeu, `lobby`

### Scenes

Contient tous les éléments affichés à l'écran

### Scripts

Contient le code associé au Scènes
* Network: Tout ce qui est utilisé pour la communication entre les joueurs, que ce soit la connexion ou l'échange de données via RPC

## Utilisation (Release)

### Serveur 

```
./MiniBattle.x86_64 --headless -- --server
```

### Clients

```
./MiniBattle.x86_64
```

## Utilisation (Source)

### Serveur 

```
<chemin de l'éxecutable godot> --headless --path "<chemin du projet>" res://Scenes/signaling_server.tscn
```

### Clients

```
<chemin de l'éxecutable godot> --path "<chemin du projet>" res://Scenes/lobby.tscn
```
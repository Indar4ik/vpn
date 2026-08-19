infocmp -a xterm-kitty | ssh edis 'mkdir -p ~/.terminfo && tic -x -o ~/.terminfo /dev/stdin'

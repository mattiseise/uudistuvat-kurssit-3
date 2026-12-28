#!/bin/bash
# Pitäisi kertoa, onko tiedostossa yli 10 riviä. Tässä on neljä virhettä.
tiedosto = "$1"
if [ -f $tiedosto ]; then
    rivit=$(wc -l < "$tiedosto")
    if [[ "$rivit" > 10 ]]; then
        echo "Paljon rivejä: $rivit"
    fi
else
    echo "Tiedostoa ei ole"
    exit 0
fi

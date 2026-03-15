#!/usr/bin/env bash

set -eu

#### Set these
readonly LAST_FM_API_KEY=''
readonly LAST_FM_USER=''
readonly RED_API_KEY=''
####

readonly SERVER="$1"
if [[ "$2" == '' ]]; then
	readonly TARGET="$3"
else
	readonly TARGET="$2"
fi
shift; shift

function say_result {
	qdbus org.kde.konversation /irc say "$SERVER" "$TARGET" "$1"
}

readonly NP="$(curl -sS --data-urlencode "user=$LAST_FM_USER" --data-urlencode "api_key=$LAST_FM_API_KEY" "http://ws.audioscrobbler.com/2.0/?method=user.getrecenttracks&format=json&limit=1" | jq -r '.recenttracks.track[0]')"
readonly TRACK="$(echo "$NP" | jq -r '.name')"
readonly ALBUM="$(echo "$NP" | jq -r '.album."#text"')"
readonly ARTIST="$(echo "$NP" | jq -r '.artist."#text"')"
readonly RED_METADATA="$(curl -sS --get -H "Authorization: $RED_API_KEY" --data-urlencode "artistname=$ARTIST" --data-urlencode "searchstr=$ALBUM" 'https://redacted.sh/ajax.php?action=browse' | jq -r '.response.results | if length == 1 then "| https://redacted.sh/torrents.php?id=\(.[0].groupId) | \(.[0].tags | join(", "))" else empty end')"

say_result "/me is listening to $ARTIST - $TRACK from $ALBUM $RED_METADATA"

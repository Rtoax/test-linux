#!/bin/bash
set -e

readelf --syms --wide /usr/bin/clear \
	| awk '
	{
		if (match($8, "get")) {
			print "match get: "$8
		}
	}'

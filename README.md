# Adguard AI Overview Whitelist

I was annoyed by one of Adguard's filterlists removing the AI Overview feature in Google search pages. I also didn't want to manually keep up with any changes made that I would have to whitelist.

This is a project to fetch and generate a whitelist of the Adguard filters responsible for removing Google's AI Overview feature.

The PowerShell script does the following:

1. fetch the [`annoyances.txt`](https://github.com/AdguardTeam/AdguardFilters/raw/refs/heads/master/AnnoyancesFilter/Other/sections/annoyances.txt) file
2. extract the required filters
3. modify them into whitelist filters
4. save them into a file

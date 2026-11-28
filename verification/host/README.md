# Local sandbox invocation

This Linux executor permits isolated network namespaces and forbids the
netlink operation that bubblewrap usually uses to configure loopback.
`offline-bwrap` first creates a fresh user and network namespace with
loopback down, then preserves it across the nested bubblewrap invocation.
`run.sh` constructs the local filesystem view. The project and toolchain
were both under `/workspace`. These wrappers are used only for the local
transcript. A standard Linux host can run `lake comparator` directly.

The two shell files come from the verification host support of
[Vjekoslav Kovač's variation-graphs formalization](https://github.com/VjekoKovac/lean-variation-graphs/tree/ca34f8bdef70eed752e285ed7189e28c9a57dd9e/verification/host).

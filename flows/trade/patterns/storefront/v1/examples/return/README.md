# Storefront return sequence

These five independently valid wire messages demonstrate an alternative normal
return after successful delivery. The sequence covers the BAP preview request,
the BPP preview, explicit BAP commit, the committed return Contract, and the
later collector-completed refund. Intermediate return states may be notified
separately according to the Trade performance state machine.

The files are ordered by their numeric prefix. They are alternate snapshots of
one transaction, not messages to combine into one payload.

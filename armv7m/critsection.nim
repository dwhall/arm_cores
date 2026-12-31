# Copyright 2026 Dean Hall, see LICENSE for details

##
## Critical section for ARMv7-M
##

template withIrqsMasked*(body: untyped) =
  ## Runs body with every exception of configurable priority masked, including
  ## those at priority 0 (which BASEPRI cannot mask), then restores PRIMASK's
  ## previous value, so critical sections nest.
  ## NOTE: The caller MUST be in privileged mode; otherwise nothing is masked.
  ## NOTE: Do not leave body early (return, break, raise): that skips the restore.
  when defined(arm):
    # Volatile, with a memory clobber, so the compiler can neither reorder these
    # nor move body's memory accesses out of the critical section.
    var primask {.noinit.}: uint32
    {.emit: ["__asm__ volatile (\"mrs %0, primask\\n\\tcpsid i\" : \"=r\" (",
             primask, ") : : \"memory\");"].}
    body
    {.emit: ["__asm__ volatile (\"msr primask, %0\" : : \"r\" (",
             primask, ") : \"memory\");"].}
  else:
    body

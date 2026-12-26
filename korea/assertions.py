# SPDX-License-Identifier: Apache-2.0
# Appended to the common releasetools module for standalone target-files OTAs.


def FullOTA_Assertions(info):
    info.script.AppendExtra(
        'getprop("ro.boot.em.model") == "SM-G998N" || '
        'abort("E3004: This package requires SM-G998N.");'
    )
    info.script.AppendExtra(
        'getprop("ro.boot.bootloader") == "G998NKSSCHZA9" || '
        'abort("E3003: Expected Korean G998NKSSCHZA9 bootloader.");'
    )


IncrementalOTA_Assertions = FullOTA_Assertions

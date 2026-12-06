package erythrina.frontend.bpu

import chisel3._
import chisel3.util._
import erythrina.ErythBundle
import top.Config._

object BPUParmams {
    /* ------------- Branch Target Buffer ------------- */
    var BTBSize = 64
    val TagBits = XLEN - log2Ceil(BTBSize) - 2
    val IdxBits = log2Ceil(BTBSize)
}

class BPUPredInfo extends ErythBundle {
    val hit     = Bool()
    val target  = UInt(InstrBits.W)
    val taken   = Bool()
    val ghr     = UInt(BPUHistoryBits.W)
}
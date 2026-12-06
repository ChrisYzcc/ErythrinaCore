package erythrina.frontend.bpu

import chisel3._
import chisel3.util._
import erythrina.{ErythModule, ErythBundle}
import top.Config._

object BPUParmams {
    /* ------------- Branch Target Buffer ------------- */
    var BTBSize = 64
    val TagBits = XLEN - log2Ceil(BTBSize) - 2
    val IdxBits = log2Ceil(BTBSize)
}

class BPUTrainInfo extends ErythBundle {
    val hit = Bool()
    val pc = UInt(XLEN.W)
    val target = UInt(XLEN.W)
    val taken = Bool()

    val ghr = UInt(XLEN.W)
}

class BPUPredInfo extends ErythBundle {
    val hit     = Bool()
    val target  = UInt(InstrBits.W)
    val taken   = Bool()
    val ghr     = UInt(BPUHistoryBits.W)
}
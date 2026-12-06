package erythrina.frontend

import chisel3._
import chisel3.util._
import erythrina.ErythBundle
import erythrina.frontend.bpu.BPUPredInfo

class InstInfo extends ErythBundle {
    val valid   = Bool()
    val instr   = UInt(InstrBits.W)
    val pc      = UInt(PAddrBits.W)

    val bpu_pred = new BPUPredInfo
}

class InstFetchBlock extends ErythBundle {
    val instVec = Vec(FetchWidth, new InstInfo)
    val ftqIdx = UInt(log2Ceil(FTQSize).W)

    def fromInstInfoVec(instVec: Seq[InstInfo]) = {
        require(instVec.length == FetchWidth, s"InstFetchBlock.fromInstInfoVec: expected ${FetchWidth} elements, got ${instVec.length}")
        this := 0.U.asTypeOf(new InstFetchBlock)
        this.instVec := VecInit(instVec)
    }
}

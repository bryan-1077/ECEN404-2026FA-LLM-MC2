// file = 0; split type = patterns; threshold = 100000; total count = 0.
#include <stdio.h>
#include <stdlib.h>
#include <strings.h>
#include "rmapats.h"

void  schedNewEvent (struct dummyq_struct * I1467, EBLK  * I1462, U  I623);
void  schedNewEvent (struct dummyq_struct * I1467, EBLK  * I1462, U  I623)
{
    U  I1758;
    U  I1759;
    U  I1760;
    struct futq * I1761;
    struct dummyq_struct * pQ = I1467;
    I1758 = ((U )vcs_clocks) + I623;
    I1760 = I1758 & ((1 << fHashTableSize) - 1);
    I1462->I669 = (EBLK  *)(-1);
    I1462->I670 = I1758;
    if (0 && rmaProfEvtProp) {
        vcs_simpSetEBlkEvtID(I1462);
    }
    if (I1758 < (U )vcs_clocks) {
        I1759 = ((U  *)&vcs_clocks)[1];
        sched_millenium(pQ, I1462, I1759 + 1, I1758);
    }
    else if ((peblkFutQ1Head != ((void *)0)) && (I623 == 1)) {
        I1462->I672 = (struct eblk *)peblkFutQ1Tail;
        peblkFutQ1Tail->I669 = I1462;
        peblkFutQ1Tail = I1462;
    }
    else if ((I1761 = pQ->I1368[I1760].I692)) {
        I1462->I672 = (struct eblk *)I1761->I690;
        I1761->I690->I669 = (RP )I1462;
        I1761->I690 = (RmaEblk  *)I1462;
    }
    else {
        sched_hsopt(pQ, I1462, I1758);
    }
}
#ifdef __cplusplus
extern "C" {
#endif
void SinitHsimPats(void);
#ifdef __cplusplus
}
#endif

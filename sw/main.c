#define FIR_BASE 0x40000000

volatile unsigned int* fir_sample =
    (unsigned int*)(FIR_BASE + 0x00);

volatile unsigned int* fir_output =
    (unsigned int*)(FIR_BASE + 0x04);

volatile unsigned int* fir_status =
    (unsigned int*)(FIR_BASE + 0x08);

volatile unsigned int* fir_coeff0 =
    (unsigned int*)(FIR_BASE + 0x10);

volatile unsigned int* fir_coeff1 =
    (unsigned int*)(FIR_BASE + 0x14);

volatile unsigned int* fir_coeff2 =
    (unsigned int*)(FIR_BASE + 0x18);

volatile unsigned int* fir_coeff3 =
    (unsigned int*)(FIR_BASE + 0x1C);

int main()
{
    // Program coefficients

    *fir_coeff0 = 1;
    *fir_coeff1 = 2;
    *fir_coeff2 = 3;
    *fir_coeff3 = 4;

    // Send sample

    *fir_sample = 100;

    // Read output

    unsigned int y;

    y = *fir_output;

    while (1);

    return 0;
}

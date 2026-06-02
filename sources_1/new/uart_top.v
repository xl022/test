module uart_top(
 input sys_clk , //�ⲿ 50MHz ʱ��
 input sys_rst_n, //ϵ�ⲿ��λ�źţ�����Ч
 input [7:0]bilinear_gray, 
//UART �˿�
 input uart_rxd , //UART ���ն˿�
 output uart_txd ,//UART ���Ͷ˿�
 output  uart_rx_done 
 );
//parameter define
parameter CLK_FREQ = 50000000; //����ϵͳʱ��Ƶ��
parameter UART_BPS = 115200 ; //���崮�ڲ�����

//wire define
//UART ��������ź�
wire [7:0] uart_rx_data; //UART ��������

//*****************************************************
//** main code
//*****************************************************

//���ڽ���ģ��
rx #(
.CLK_FREQ (CLK_FREQ),
.UART_BPS (UART_BPS)
)
rx(
.clk (sys_clk ),
.rst_n (sys_rst_n ),
.uart_rxd (uart_rxd ),
.uart_rx_done (uart_rx_done),
.uart_rx_data (uart_rx_data)
);

//���ڷ���ģ��
tx #(
.CLK_FREQ (CLK_FREQ),
.UART_BPS (UART_BPS)
)
tx(
.clk (sys_clk ),
.bilinear_gray (bilinear_gray),
.rst_n (sys_rst_n ),
.uart_tx_en (uart_rx_done),
.uart_tx_data (uart_rx_data),
.uart_txd (uart_txd ),
.uart_tx_busy ( )
);
endmodule
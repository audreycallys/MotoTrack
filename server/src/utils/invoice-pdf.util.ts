import PDFDocument from "pdfkit";
import { invoiceLogo } from "./invoice-logo";

// ========================================
// TYPES
// ========================================

interface InvoiceItem {
  name: string;
  itemType: string;
  quantity: number;
  unitPrice: string | number;
  subtotal: string | number;
}

interface InvoiceData {
  invoiceNumber: string;
  invoiceIssuedAt: Date;
  serviceOrderId: number;

  customerName: string;
  customerEmail: string;

  vehicleBrand: string;
  vehicleModel: string;
  plateNumber: string;
  mileage: number | null;

  paymentMethod: string;
  paymentStatus: string;

  items: InvoiceItem[];

  finalTotal: string | number;
  finalNotes: string | null;
}

// ========================================
// DESIGN SYSTEM
// ========================================

const COLORS = {
  primary: "#F56413",
  dark: "#1C2333",

  white: "#FFFFFF",

  background: "#F5F6F8",
  border: "#E5E7EB",

  textPrimary: "#1C2333",
  textSecondary: "#6B7280",

  primarySoft: "#FFF1E8",

  success: "#16A34A",
  successSoft: "#EFF7F1",
};

const FONT = {
  regular: "Helvetica",
  medium: "Helvetica-Bold",
  bold: "Helvetica-Bold",
};

const MARGIN = 42;

// ========================================
// FORMATTERS
// ========================================

const rupiah = (value: string | number) =>
  `Rp ${Number(value).toLocaleString("id-ID", {
    minimumFractionDigits: 0,
    maximumFractionDigits: 2,
  })}`;

const formatNumber = (value: string | number) =>
  Number(value).toLocaleString("id-ID", {
    minimumFractionDigits: 0,
    maximumFractionDigits: 2,
  });

const formatDate = (value: Date) =>
  new Intl.DateTimeFormat("en-GB", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    timeZone: "Asia/Jakarta",
  }).format(value);

const paymentMethodLabel = (method: string) => {
  switch (method) {
    case "xendit":
      return "Online Payment (Xendit)";

    case "cash":
      return "Cash Payment";

    default:
      return method.toUpperCase();
  }
};

const itemTypeLabel = (type: string) => {
  switch (type) {
    case "service":
      return "Service & Labor";

    case "part":
      return "Spare Part";

    default:
      return type;
  }
};

// ========================================
// GENERATE INVOICE PDF
// ========================================

export const generateInvoicePdf = (data: InvoiceData): Promise<Buffer> => {
  return new Promise<Buffer>((resolve, reject) => {
    const doc = new PDFDocument({
      size: "A4",
      margin: MARGIN,
      bufferPages: true,

      info: {
        Title: `Invoice ${data.invoiceNumber}`,
        Author: "MotoTrack",
        Subject: "Motorcycle Workshop Service Invoice",
        Creator: "MotoTrack",
      },
    });

    const chunks: Buffer[] = [];

    doc.on("data", (chunk: Buffer) => {
      chunks.push(chunk);
    });

    doc.on("end", () => {
      resolve(Buffer.concat(chunks));
    });

    doc.on("error", reject);

    try {
      const pageWidth = doc.page.width;
      const pageHeight = doc.page.height;

      const contentWidth = pageWidth - MARGIN * 2;
      const contentRight = pageWidth - MARGIN;

      // Reserve space for footer
      const contentBottom = pageHeight - 80;

      let y = MARGIN;

      // ========================================
      // TEXT HELPER
      // ========================================

      const text = (
        value: string,
        x: number,
        top: number,
        options: {
          size?: number;
          color?: string;
          bold?: boolean;
          width?: number;
          align?: "left" | "center" | "right";
        } = {},
      ) => {
        doc
          .font(options.bold ? FONT.bold : FONT.regular)
          .fontSize(options.size ?? 10)
          .fillColor(options.color ?? COLORS.textPrimary)
          .text(value, x, top, {
            width: options.width ?? contentWidth,
            align: options.align ?? "left",
            lineGap: 2,
          });
      };

      // ========================================
      // DIVIDER
      // ========================================

      const divider = (top: number) => {
        doc
          .save()
          .moveTo(MARGIN, top)
          .lineTo(contentRight, top)
          .lineWidth(0.7)
          .strokeColor(COLORS.border)
          .stroke()
          .restore();
      };

      // ========================================
      // PAGE HEADER
      // ========================================

      const drawPageHeader = (continuation = false) => {
        // Orange accent
        doc.rect(0, 0, pageWidth, 7).fill(COLORS.primary);

        // Actual MotoTrack logo
        const logo = Buffer.from(invoiceLogo, "base64");

        doc.image(logo, MARGIN, MARGIN, {
          fit: [45, 42],
          align: "center",
          valign: "center",
        });

        // MotoTrack wordmark
        const brandX = MARGIN + 54;

        doc
          .font(FONT.bold)
          .fontSize(24)
          .fillColor(COLORS.dark)
          .text("Moto", brandX, MARGIN + 1, {
            continued: true,
            lineBreak: false,
          });

        doc.fillColor(COLORS.primary).text("Track", {
          continued: false,
          lineBreak: false,
        });

        text("Your ride, our priority.", brandX, MARGIN + 30, {
          size: 9,
          color: COLORS.textSecondary,
          width: 220,
        });

        // Invoice title
        text("INVOICE", contentRight - 185, MARGIN, {
          size: 26,
          bold: true,
          align: "right",
          width: 185,
        });

        text(data.invoiceNumber, contentRight - 185, MARGIN + 34, {
          size: 10,
          color: COLORS.textSecondary,
          align: "right",
          width: 185,
        });

        // Paid status
        doc
          .roundedRect(contentRight - 68, MARGIN + 52, 68, 23, 6)
          .fill(COLORS.successSoft);

        text(data.paymentStatus.toUpperCase(), contentRight - 68, MARGIN + 59, {
          size: 9,
          color: COLORS.success,
          bold: true,
          width: 68,
          align: "center",
        });

        divider(MARGIN + 90);

        y = MARGIN + 109;

        if (continuation) {
          text("Service Invoice - Continued", MARGIN, y, {
            size: 11,
            bold: true,
          });

          y += 24;
        }
      };

      // ========================================
      // NEW PAGE
      // ========================================

      const newPage = () => {
        doc.addPage({
          size: "A4",
          margin: MARGIN,
        });

        drawPageHeader(true);
      };

      const ensureSpace = (required: number) => {
        if (y + required > contentBottom) {
          newPage();
        }
      };

      // ========================================
      // CUSTOMER & INVOICE INFORMATION
      // ========================================

      const drawCustomerInformation = () => {
        const gap = 22;

        const columnWidth = (contentWidth - gap) / 2;

        const rightX = MARGIN + columnWidth + gap;

        const startY = y;

        text("BILL TO", MARGIN, startY, {
          size: 9,
          bold: true,
          color: COLORS.primary,
          width: columnWidth,
        });

        text(data.customerName, MARGIN, startY + 20, {
          size: 14,
          bold: true,
          width: columnWidth,
        });

        const customerNameBottom = doc.y;

        text(data.customerEmail, MARGIN, customerNameBottom + 5, {
          size: 10,
          color: COLORS.textSecondary,
          width: columnWidth,
        });

        const leftBottom = doc.y;

        text("INVOICE INFORMATION", rightX, startY, {
          size: 9,
          bold: true,
          color: COLORS.primary,
          width: columnWidth,
        });

        text(
          `Issue Date: ${formatDate(data.invoiceIssuedAt)}`,
          rightX,
          startY + 20,
          {
            size: 10,
            width: columnWidth,
          },
        );

        text(`Service Order: #${data.serviceOrderId}`, rightX, doc.y + 6, {
          size: 10,
          width: columnWidth,
        });

        text(
          `Payment: ${paymentMethodLabel(data.paymentMethod)}`,
          rightX,
          doc.y + 6,
          {
            size: 10,
            width: columnWidth,
          },
        );

        const rightBottom = doc.y;

        y = Math.max(leftBottom, rightBottom) + 24;
      };

      // ========================================
      // VEHICLE CARD
      // ========================================

      const drawVehicleInformation = () => {
        const vehicleName = `${data.vehicleBrand} ${data.vehicleModel}`.trim();

        doc.font(FONT.bold).fontSize(15);

        const nameHeight = doc.heightOfString(vehicleName, {
          width: contentWidth - 32,
          lineGap: 2,
        });

        const cardHeight = 90 + Math.max(0, nameHeight - 18);

        ensureSpace(cardHeight + 20);

        doc
          .roundedRect(MARGIN, y, contentWidth, cardHeight, 9)
          .fill(COLORS.background);

        // Orange left accent
        doc
          .roundedRect(MARGIN, y + 12, 4, cardHeight - 24, 2)
          .fill(COLORS.primary);

        text("VEHICLE INFORMATION", MARGIN + 16, y + 14, {
          size: 9,
          bold: true,
          color: COLORS.primary,
          width: contentWidth - 32,
        });

        text(vehicleName, MARGIN + 16, y + 33, {
          size: 15,
          bold: true,
          width: contentWidth - 32,
        });

        const mileage =
          data.mileage === null ? "-" : `${formatNumber(data.mileage)} km`;

        text(
          `Plate: ${data.plateNumber}   |   Mileage: ${mileage}`,
          MARGIN + 16,
          doc.y + 6,
          {
            size: 10,
            color: COLORS.textSecondary,
            width: contentWidth - 32,
          },
        );

        y += cardHeight + 26;
      };

      // ========================================
      // TABLE COLUMNS
      // ========================================

      const columns = {
        description: {
          x: MARGIN + 12,
          width: contentWidth - 246,
        },

        quantity: {
          x: contentRight - 228,
          width: 40,
        },

        unitPrice: {
          x: contentRight - 181,
          width: 81,
        },

        subtotal: {
          x: contentRight - 94,
          width: 82,
        },
      };

      // ========================================
      // TABLE HEADER
      // ========================================

      const drawTableHeader = () => {
        doc.roundedRect(MARGIN, y, contentWidth, 34, 5).fill(COLORS.dark);

        const headerY = y + 11;

        const headerOptions = {
          size: 9,
          color: COLORS.white,
          bold: true,
        };

        text("Description", columns.description.x, headerY, {
          ...headerOptions,
          width: columns.description.width,
        });

        text("Qty", columns.quantity.x, headerY, {
          ...headerOptions,
          width: columns.quantity.width,
          align: "center",
        });

        text("Unit Price", columns.unitPrice.x, headerY, {
          ...headerOptions,
          width: columns.unitPrice.width,
          align: "right",
        });

        text("Amount", columns.subtotal.x, headerY, {
          ...headerOptions,
          width: columns.subtotal.width,
          align: "right",
        });

        y += 34;
      };

      // ========================================
      // TABLE ROW
      // ========================================

      const drawTableRow = (item: InvoiceItem, index: number) => {
        doc.font(FONT.bold).fontSize(10);

        const nameHeight = doc.heightOfString(item.name, {
          width: columns.description.width,
          lineGap: 2,
        });

        doc.font(FONT.regular).fontSize(8);

        const typeHeight = doc.heightOfString(itemTypeLabel(item.itemType), {
          width: columns.description.width,
          lineGap: 2,
        });

        const rowHeight = Math.max(49, nameHeight + typeHeight + 23);

        // Continue table on a new page
        if (y + rowHeight > contentBottom) {
          newPage();
          drawTableHeader();
        }

        if (y + rowHeight > contentBottom) {
          throw new Error("Service item is too long for invoice page");
        }

        const background = index % 2 === 0 ? COLORS.white : COLORS.background;

        doc.rect(MARGIN, y, contentWidth, rowHeight).fill(background);

        // Item name
        text(item.name, columns.description.x, y + 11, {
          size: 10,
          bold: true,
          width: columns.description.width,
        });

        // Item type
        text(itemTypeLabel(item.itemType), columns.description.x, doc.y + 3, {
          size: 8,
          color: COLORS.textSecondary,
          width: columns.description.width,
        });

        // Quantity
        text(String(item.quantity), columns.quantity.x, y + 15, {
          size: 10,
          width: columns.quantity.width,
          align: "center",
        });

        // Unit price
        text(formatNumber(item.unitPrice), columns.unitPrice.x, y + 15, {
          size: 10,
          width: columns.unitPrice.width,
          align: "right",
        });

        // Subtotal
        text(formatNumber(item.subtotal), columns.subtotal.x, y + 15, {
          size: 10,
          bold: true,
          width: columns.subtotal.width,
          align: "right",
        });

        y += rowHeight;

        divider(y);
      };

      // ========================================
      // SERVICE DETAILS TABLE
      // ========================================

      const drawServiceDetails = () => {
        ensureSpace(100);

        text("Service Details", MARGIN, y, {
          size: 15,
          bold: true,
        });

        text("All amounts are in Indonesian Rupiah (IDR).", MARGIN, doc.y + 5, {
          size: 9,
          color: COLORS.textSecondary,
        });

        y = doc.y + 12;

        drawTableHeader();

        if (data.items.length === 0) {
          text("No detailed service items recorded.", MARGIN + 12, y + 14, {
            size: 10,
            color: COLORS.textSecondary,
            width: contentWidth - 24,
          });

          y += 44;
          divider(y);
        } else {
          data.items.forEach((item, index) => {
            drawTableRow(item, index);
          });
        }

        y += 22;
      };

      // ========================================
      // PAYMENT TOTAL
      // ========================================

      const drawPaymentTotal = () => {
        ensureSpace(120);

        const subtotal = data.items.reduce(
          (sum, item) => sum + Number(item.subtotal),
          0,
        );

        if (data.items.length > 0) {
          text("Items Subtotal", MARGIN, y, {
            size: 10,
            color: COLORS.textSecondary,
            width: contentWidth - 180,
            align: "right",
          });

          text(rupiah(subtotal), contentRight - 170, y, {
            size: 11,
            bold: true,
            width: 170,
            align: "right",
          });

          y += 28;
        }

        // Official final total from backend
        doc
          .roundedRect(MARGIN, y, contentWidth, 76, 8)
          .fill(COLORS.primarySoft);

        text("TOTAL PAID", MARGIN + 17, y + 19, {
          size: 12,
          bold: true,
          width: 190,
        });

        text("Payment completed", MARGIN + 17, y + 40, {
          size: 9,
          color: COLORS.textSecondary,
          width: 190,
        });

        text(rupiah(data.finalTotal), contentRight - 260, y + 23, {
          size: 24,
          bold: true,
          color: COLORS.primary,
          width: 243,
          align: "right",
        });

        y += 100;
      };

      // ========================================
      // FINAL SERVICE NOTES
      // ========================================

      const drawServiceNotes = () => {
        const notes = data.finalNotes?.trim();

        if (!notes) return;

        ensureSpace(80);

        text("Service Notes", MARGIN, y, {
          size: 13,
          bold: true,
        });

        y = doc.y + 8;

        // PDFKit handles long text across pages.
        // Temporarily reserve footer space.
        const previousBottom = doc.page.margins.bottom;

        doc.page.margins.bottom = 80;

        doc
          .font(FONT.regular)
          .fontSize(10)
          .fillColor(COLORS.textSecondary)
          .text(notes, MARGIN, y, {
            width: contentWidth,
            lineGap: 4,
          });

        doc.page.margins.bottom = previousBottom;

        y = doc.y + 20;
      };

      // ========================================
      // THANK YOU MESSAGE
      // ========================================

      const drawThankYou = () => {
        ensureSpace(62);

        divider(y);

        y += 17;

        text("Thank you for choosing MotoTrack.", MARGIN, y, {
          size: 11,
          bold: true,
          align: "center",
        });

        text("Your ride, our priority.", MARGIN, doc.y + 5, {
          size: 9,
          color: COLORS.textSecondary,
          align: "center",
        });

        y = doc.y + 12;
      };

      // ========================================
      // FOOTER FOR ALL PAGES
      // ========================================

      const drawFooters = () => {
        const pages = doc.bufferedPageRange();

        for (let index = 0; index < pages.count; index++) {
          doc.switchToPage(pages.start + index);

          const footerY = doc.page.height - 58;

          divider(footerY - 8);

          doc
            .font(FONT.regular)
            .fontSize(8)
            .fillColor(COLORS.textSecondary)
            .text("This is a digitally generated invoice.", MARGIN, footerY, {
              width: contentWidth - 80,
              lineBreak: false,
            });

          doc
            .font(FONT.regular)
            .fontSize(8)
            .fillColor(COLORS.textSecondary)
            .text(
              `Page ${index + 1} of ${pages.count}`,
              contentRight - 80,
              footerY,
              {
                width: 80,
                align: "right",
                lineBreak: false,
              },
            );

          doc.rect(0, doc.page.height - 5, pageWidth, 5).fill(COLORS.primary);
        }
      };

      // ========================================
      // BUILD DOCUMENT
      // ========================================

      drawPageHeader();

      drawCustomerInformation();

      drawVehicleInformation();

      drawServiceDetails();

      drawPaymentTotal();

      drawServiceNotes();

      drawThankYou();

      drawFooters();

      doc.end();
    } catch (error) {
      doc.destroy();
      reject(error);
    }
  });
};
